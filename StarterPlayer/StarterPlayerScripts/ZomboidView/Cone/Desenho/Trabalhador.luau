--!strict
--!native

--copia por Actor

const Raiz = script:FindFirstAncestor("Cone")

const Config = require(Raiz.Nucleo.Configuracoes)
const Calculo = require(Raiz.Desenho.Calculo)

const RunService = game:GetService("RunService")

type Posto = {
	Numero: number, Total: number, Canal: SharedTable?, Trabalho: number, Passada: number, Sequencia: number, Blocos: number, Tarefa: thread?,
}

const Bloco: number = Calculo.Bloco
const Largura: number = Calculo.Largura
const Colunas: number = Largura // Bloco
const Todos: number = Colunas * (Calculo.Altura // Bloco)
const Cabecalho: number = 8
const Registro: number = Bloco * Bloco * 4 + 4
const Capacidade: number = 64
const Foto: Calculo.Foto = Calculo.Foto

const Saida: buffer = buffer.create(Cabecalho + Capacidade * Registro)
-- ja definitivos
const Fechados: buffer = buffer.create(Todos)
const Posto: Posto = { Numero = 0, Total = 1, Canal = nil, Trabalho = 0, Passada = 0, Sequencia = 0, Blocos = 0, Tarefa = nil }

const function Enviar(Final: boolean)
	const Canal: SharedTable? = Posto.Canal
	if not Canal then return end
	if Posto.Blocos == 0 and not Final then return end
	buffer.writeu16(Saida, 0, Posto.Trabalho)
	buffer.writeu16(Saida, 2, Posto.Blocos)
	buffer.writeu8(Saida, 4, Posto.Passada)
	buffer.writeu8(Saida, 5, if Final then 1 else 0)
	const Usados: number = Cabecalho + Posto.Blocos * Registro
	const Pacote: buffer = buffer.create(Usados)
	buffer.copy(Pacote, 0, Saida, 0, Usados)
	Canal["R" .. (Posto.Numero + 1) .. "_" .. Posto.Sequencia] = Pacote
	Posto.Sequencia += 1
	Posto.Blocos = 0
	SharedTable.increment(Canal, "S" .. (Posto.Numero + 1), 1)
end

const function Trabalhar()
	for Indice, Parada in Calculo.Passadas do
		Foto.Parada = Parada
		Posto.Passada = Indice
		for Numero = Posto.Numero, Todos - 1, Posto.Total do
			if buffer.readu8(Fechados, Numero) == 1 then continue end
			const Coluna: number = Numero % Colunas
			const Linha: number = Numero // Colunas
			if not Calculo.Resolver(Coluna * Bloco, Linha * Bloco, Bloco) then buffer.writeu8(Fechados, Numero, 1) end
			const Inicio: number = Cabecalho + Posto.Blocos * Registro
			buffer.writeu16(Saida, Inicio, Coluna)
			buffer.writeu16(Saida, Inicio + 2, Linha)
			for Fileira = 0, Bloco - 1 do
				buffer.copy(Saida, Inicio + 4 + Fileira * Bloco * 4, Calculo.Pixels, ((Linha * Bloco + Fileira) * Largura + Coluna * Bloco) * 4, Bloco * 4)
			end
			Posto.Blocos += 1
			if Posto.Blocos >= Capacidade then Enviar(false) end
		end
		Enviar(true)
	end
end

return function(Ator: Actor)
	Calculo.Parametros.FilterType = Enum.RaycastFilterType.Exclude
	Calculo.Parametros.RespectCanCollide = Config.Colisao

	Ator:BindToMessage("Iniciar", function(Canal: SharedTable, Numero: number, Total: number)
		Posto.Canal = Canal
		Posto.Numero = Numero
		Posto.Total = Total
		Posto.Sequencia = 0
		Posto.Blocos = 0
	end)

	--filtro so em serie
	Ator:BindToMessage("Comecar", function(Mensagem)
		Foto.Origem = Mensagem.Origem
		Foto.Frente = Mensagem.Frente
		Foto.Direita = Mensagem.Direita
		Foto.Cima = Mensagem.Cima
		Foto.Olho = Mensagem.Olho
		Foto.Esquerda = Mensagem.Esquerda
		Foto.Abertura = Mensagem.Abertura
		Foto.Alcance = Mensagem.Alcance
		Foto.Multiplicador = Mensagem.Multiplicador
		Foto.Tempo = Config.Calculo.Tempo
		Calculo.Pocas = Mensagem.Pocas
		Calculo.Parametros.FilterDescendantsInstances = Mensagem.Filtro
		Calculo.Reiniciar()
		buffer.fill(Fechados, 0, 0)
		Posto.Trabalho = Mensagem.Trabalho
		Posto.Blocos = 0
		Posto.Tarefa = coroutine.create(Trabalhar)
	end)

	RunService.Heartbeat:ConnectParallel(function()
		const Tarefa: thread? = Posto.Tarefa
		if not Tarefa then return end
		Foto.Relogio = os.clock()
		const Certo: boolean = coroutine.resume(Tarefa)
		if not Certo then
			Posto.Tarefa = nil
			return
		end
		if coroutine.status(Tarefa) == "dead" then Posto.Tarefa = nil end
		Enviar(false)
	end)

	Ator:SetAttribute("Pronto", true)
end
