--!strict
--!native
--[[
	GameAnimeBase · Zero Interactive
	Essa base é da Zero Interactive. Criada pelo Jacket.

	Módulo:  StarterPlayer/StarterPlayerScripts/ZomboidView/Cone/Desenho/Exato.luau
	Docs:    Documentação/
]]

const Raiz = script:FindFirstAncestor("Cone")

const Config = require(Raiz.Nucleo.Configuracoes)
const Estado = require(Raiz.Nucleo.Estado)
const Visao = require(Raiz.Mundo.Visao)
const Lampadas = require(Raiz.Mundo.Lampadas)
const Ambiente = require(Raiz.Mundo.Ambiente)
const Calculo = require(Raiz.Desenho.Calculo)
const Mascara = require(Raiz.Desenho.Mascara)

type Equipe = {
	Atores: { Actor }, Canal: SharedTable?, Trabalho: number, Rodando: boolean, Mostrada: number, Lidos: { number }, Concluidos: { number },
}

const Largura: number = Calculo.Largura
const Bloco: number = Calculo.Bloco
const Registro: number = Bloco * Bloco * 4 + 4
const Cabecalho: number = 8
const Volta: number = 2 * math.pi

const Foto: Calculo.Foto = Calculo.Foto
const Equipe: Equipe = { Atores = {}, Canal = nil, Trabalho = 0, Rodando = false, Mostrada = 0, Lidos = {}, Concluidos = {} }

Calculo.Parametros = Estado.Raios

const Exato = {}
Exato.Pixels = Calculo.Pixels
Exato.Ponto = Vector3.zero
Exato.Ancora = Vector2.zero
Exato.Passada = 0
Exato.Pronto = false

const function Escuro(): number
	return math.lerp(Config.Escuro.Noite, Config.Escuro.Dia, Estado.Rastreio.Luz) * (1 + Config.Neblina.Escurece * Ambiente.Clima())
end

const function Ligar(): boolean
	if Equipe.Canal then return true end
	const Pasta: Instance? = Raiz:FindFirstChild("Trabalhadores")
	if not Pasta then return false end
	table.clear(Equipe.Atores)
	for _, Filho in Pasta:GetChildren() do
		if not Filho:IsA("Actor") then continue end
		if Filho:GetAttribute("Pronto") ~= true then return false end
		table.insert(Equipe.Atores, Filho)
	end
	const Total: number = #Equipe.Atores
	if Total == 0 then return false end
	const Canal: SharedTable = SharedTable.new()
	for Indice = 1, Total do
		Canal["S" .. Indice] = 0
		Equipe.Lidos[Indice] = 0
		Equipe.Concluidos[Indice] = 0
		Equipe.Atores[Indice]:SendMessage("Iniciar", Canal, Indice - 1, Total)
	end
	Equipe.Canal = Canal
	return true
end

--foto da cena
function Exato.Iniciar()
	const Camera: Camera = Estado.Camera
	const Tela: Vector2 = Camera.ViewportSize
	const Cone = Visao.Cone
	const Quadro: CFrame = Camera.CFrame
	const Tangente: number = math.tan(math.rad(Camera.FieldOfView) / 2)
	Foto.Origem = Quadro.Position
	Foto.Frente = Quadro.LookVector
	Foto.Direita = Quadro.RightVector * (Tangente * Tela.X / Tela.Y)
	Foto.Cima = Quadro.UpVector * Tangente
	Foto.Olho = Cone.Pe + Vector3.yAxis * Config.Olho
	Foto.Esquerda = Cone.Esquerda
	Foto.Abertura = Cone.Abertura
	Foto.Alcance = Cone.Alcance
	Foto.Multiplicador = Escuro()
	table.clear(Calculo.Pocas)
	for Indice = 1, Lampadas.Livro.Acesas do
		const Poca = Lampadas.Livro.Pocas[Indice]
		if Poca.Visivel then table.insert(Calculo.Pocas, { Centro = Poca.Centro, Raio = Poca.Raio }) end
	end
	Exato.Ponto = Cone.Pe
	const Ponto: Vector3 = Camera:WorldToViewportPoint(Cone.Pe)
	Exato.Ancora = Vector2.new(Ponto.X, Ponto.Y)
	Exato.Passada = 0
	Exato.Pronto = false
	Calculo.Reiniciar()
	-- sem imagem so a pose
	Equipe.Rodando = Mascara.Pronto and Ligar()
	if not Equipe.Rodando then return end
	Equipe.Trabalho = (Equipe.Trabalho + 1) % 65536
	Equipe.Mostrada = 0
	for Indice = 1, #Equipe.Concluidos do Equipe.Concluidos[Indice] = 0 end
	const Mensagem = {
		Trabalho = Equipe.Trabalho, Origem = Foto.Origem, Frente = Foto.Frente, Direita = Foto.Direita, Cima = Foto.Cima,
		Olho = Foto.Olho, Esquerda = Foto.Esquerda, Abertura = Foto.Abertura, Alcance = Foto.Alcance, Multiplicador = Foto.Multiplicador,
		Pocas = table.clone(Calculo.Pocas), Filtro = Estado.Raios.FilterDescendantsInstances,
	}
	for _, Ator in Equipe.Atores do
		Ator:SendMessage("Comecar", Mensagem)
	end
end

function Exato.Passo(): boolean
	if not Equipe.Rodando then return true end
	const Canal: SharedTable = Equipe.Canal :: SharedTable
	for Indice = 1, #Equipe.Atores do
		const Enviados: number = Canal["S" .. Indice] :: number
		while Equipe.Lidos[Indice] < Enviados do
			const Chave: string = "R" .. Indice .. "_" .. Equipe.Lidos[Indice]
			const Pacote: buffer? = Canal[Chave] :: buffer?
			Canal[Chave] = nil
			Equipe.Lidos[Indice] += 1
			if Pacote == nil or buffer.readu16(Pacote, 0) ~= Equipe.Trabalho then continue end
			for Numero = 0, buffer.readu16(Pacote, 2) - 1 do
				const Inicio: number = Cabecalho + Numero * Registro
				const Coluna: number = buffer.readu16(Pacote, Inicio)
				const Linha: number = buffer.readu16(Pacote, Inicio + 2)
				for Fileira = 0, Bloco - 1 do
					buffer.copy(Calculo.Pixels, ((Linha * Bloco + Fileira) * Largura + Coluna * Bloco) * 4, Pacote, Inicio + 4 + Fileira * Bloco * 4, Bloco * 4)
				end
			end
			if buffer.readu8(Pacote, 5) == 1 then Equipe.Concluidos[Indice] = math.max(Equipe.Concluidos[Indice], buffer.readu8(Pacote, 4)) end
		end
	end
	Exato.Passada = math.min(table.unpack(Equipe.Concluidos))
	--gravar custa
	if Exato.Passada >= Config.Calculo.Mostrar and Exato.Passada > Equipe.Mostrada then
		Equipe.Mostrada = Exato.Passada
		Exato.Pronto = true
	end
	Equipe.Rodando = Exato.Passada < #Calculo.Passadas
	return not Equipe.Rodando
end

-- cone + 3 retas
function Exato.Ve(Posicao: Vector3, Raio: number): boolean
	const Lateral: number = Posicao.X - Foto.Olho.X
	const Profundo: number = Posicao.Z - Foto.Olho.Z
	const Distancia: number = math.sqrt(Lateral * Lateral + Profundo * Profundo)
	if Distancia > Foto.Alcance + Raio then return false end
	if Distancia > Config.Alcance.Percepcao + Raio then
		const Angulo: number = (math.atan2(-Lateral, -Profundo) - Foto.Esquerda) % Volta
		const Folga: number = math.atan2(Raio, Distancia)
		if Angulo > Foto.Abertura + Folga and Angulo < Volta - Folga then return false end
	end
	for _, Altura in { 0, 1.4, -1.2 } do
		const Diferenca: Vector3 = Posicao + Vector3.new(0, Altura, 0) - Foto.Olho
		const Tamanho: number = Diferenca.Magnitude
		if Tamanho < 0.5 then return true end
		const Acerto: RaycastResult? = Calculo.Rastrear(Foto.Olho, Diferenca)
		if not Acerto or (Acerto.Position - Foto.Olho).Magnitude >= Tamanho - Raio * 0.5 then return true end
	end
	return false
end

function Exato.Limpar()
	Equipe.Rodando = false
	Calculo.Limpar()
end

return Exato
