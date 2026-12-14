--!strict
--!native
--[[
	GameAnimeBase · Zero Interactive
	Essa base é da Zero Interactive. Criada pelo Jacket.

	Módulo:  StarterPlayer/StarterPlayerScripts/ZomboidView/Cone/Desenho/Calculo.luau
	Docs:    Documentação/
]]

-- sem Estado, roda no Actor

const Raiz = script:FindFirstAncestor("Cone")

const Config = require(Raiz.Nucleo.Configuracoes)

const Workspace = game:GetService("Workspace")

export type Foto = {
	Origem: Vector3, Frente: Vector3, Direita: Vector3, Cima: Vector3, Olho: Vector3,
	Esquerda: number, Abertura: number, Alcance: number, Relogio: number, Tempo: number,
	Amostras: number, Parada: number, Multiplicador: number,
}
export type Poca = { Centro: Vector3, Raio: number }
type Contagem = { Paredes: number, Primeira: number, Percorrido: number }

const Volta: number = 2 * math.pi
const Largura: number = Config.Mascara.Largura
const Altura: number = Config.Mascara.Altura
const Margem: number = Config.Mascara.Margem
const Desconhecido: number = 255
const Teto: number = 250
const Borda: number = math.rad(Config.Borda.Graus)

const Niveis: buffer = buffer.create((Largura + 1) * (Altura + 1))
const Contagem: Contagem = { Paredes = 0, Primeira = 0, Percorrido = 0 }
const Fantasmas: { [BasePart]: boolean } = {}

const Calculo = {}
Calculo.Largura = Largura
Calculo.Altura = Altura
Calculo.Bloco = Config.Calculo.Bloco
Calculo.Passadas = table.freeze({ 16, 8, 4, 2, 1 }) :: { number }
Calculo.Pixels = buffer.create(Largura * Altura * 4)
Calculo.Parametros = RaycastParams.new()
Calculo.Pocas = {} :: { Poca }
Calculo.Foto = {
	Origem = Vector3.zero, Frente = Vector3.zero, Direita = Vector3.zero, Cima = Vector3.zero, Olho = Vector3.zero,
	Esquerda = 0, Abertura = 0, Alcance = 0, Relogio = 0, Tempo = Config.Calculo.Tempo,
	Amostras = 0, Parada = 1, Multiplicador = 1,
} :: Foto

const Foto: Foto = Calculo.Foto

function Calculo.Fantasma(Parte: BasePart): boolean
	const Conhecido: boolean? = Fantasmas[Parte]
	if Conhecido ~= nil then return Conhecido end
	const Resposta: boolean = Parte.Transparency >= Config.Fantasma
		or Parte.LocalTransparencyModifier >= Config.Fantasma
		or Parte:GetAttribute("SeeThrough") == true
	Fantasmas[Parte] = Resposta
	return Resposta
end

const Fantasma = Calculo.Fantasma

--pula fantasma
function Calculo.Rastrear(Origem: Vector3, Direcao: Vector3): RaycastResult?
	const Acerto: RaycastResult? = Workspace:Raycast(Origem, Direcao, Calculo.Parametros)
	if not Acerto or not Fantasma(Acerto.Instance) then return Acerto end
	const Seguinte: Vector3 = Acerto.Position + Direcao.Unit * 0.05
	return Calculo.Rastrear(Seguinte, Direcao - (Seguinte - Origem))
end

const function Contar(Alvo: Vector3): number
	const Diferenca: Vector3 = Alvo - Foto.Olho
	const Distancia: number = Diferenca.Magnitude
	if Distancia < 0.1 then return 0 end
	const Direcao: Vector3 = Diferenca / Distancia
	const Folga: number = 0.05 + Distancia * 0.0005
	Contagem.Paredes = 0
	Contagem.Primeira = Distancia
	Contagem.Percorrido = 0
	for _ = 1, 12 do
		const Resta: number = Distancia - Contagem.Percorrido
		if Resta <= Folga then break end
		const Acerto: RaycastResult? = Workspace:Raycast(Foto.Olho + Direcao * Contagem.Percorrido, Direcao * Resta, Calculo.Parametros)
		if not Acerto or Acerto.Distance >= Resta - Folga then break end
		if not Fantasma(Acerto.Instance) then
			if Contagem.Paredes == 0 then Contagem.Primeira = Contagem.Percorrido + Acerto.Distance end
			Contagem.Paredes += 1
			if Contagem.Paredes >= Config.Sombra.Paredes then break end
		end
		Contagem.Percorrido += Acerto.Distance + 0.08
	end
	return Contagem.Paredes
end

const function Acesa(Alvo: Vector3): boolean
	for _, Poca in Calculo.Pocas do
		const Lampada: Vector3 = Vector3.new(Poca.Centro.X, Foto.Olho.Y, Poca.Centro.Z)
		const Diferenca: Vector3 = Alvo - Lampada
		if Diferenca.X * Diferenca.X + Diferenca.Z * Diferenca.Z > Poca.Raio ^ 2 then continue end
		if not Calculo.Rastrear(Lampada, Diferenca) then return true end
	end
	return false
end

const function Suavizar(Valor: number): number
	const Fracao: number = math.clamp(Valor, 0, 1)
	return Fracao * Fracao * (3 - 2 * Fracao)
end

--255 = sem valor
const function Escurecer(Fracao: number): number
	return math.min(Teto, math.floor(math.min(0.98, Fracao * Foto.Multiplicador) * 255 + 0.5))
end

function Calculo.Calcular(Coluna: number, Linha: number): number
	Foto.Amostras += 1
	if Foto.Amostras % 32 == 0 and os.clock() - Foto.Relogio > Foto.Tempo then coroutine.yield() end
	const Horizontal: number = (Coluna / Largura * (1 + 2 * Margem) - Margem) * 2 - 1
	const Vertical: number = 1 - (Linha / Altura * (1 + 2 * Margem) - Margem) * 2
	const Direcao: Vector3 = (Foto.Frente + Foto.Direita * Horizontal + Foto.Cima * Vertical).Unit
	const Acerto: RaycastResult? = Calculo.Rastrear(Foto.Origem, Direcao * Config.Calculo.Raio)
	if not Acerto then return Escurecer(Config.Fora.Longe) end
	const Alvo: Vector3 = Acerto.Position + Acerto.Normal * 0.04
	const Lateral: number = Acerto.Position.X - Foto.Olho.X
	const Profundo: number = Acerto.Position.Z - Foto.Olho.Z
	const Distancia: number = math.sqrt(Lateral * Lateral + Profundo * Profundo)
	const Angulo: number = (math.atan2(-Lateral, -Profundo) - Foto.Esquerda) % Volta
	const Perto: boolean = Distancia <= Config.Alcance.Percepcao + 0.5
	const Alcance: number = math.max(Foto.Alcance, 1)
	const Fora: number = math.lerp(Config.Fora.Perto, Config.Fora.Longe, Suavizar(Distancia / Alcance))
	if not Perto and (Distancia > Alcance or Angulo > Foto.Abertura) then
		return if Acesa(Alvo) then Escurecer(0.08) else Escurecer(Fora)
	end
	const Paredes: number = Contar(Alvo)
	const Atras: number = (Alvo - Foto.Olho).Magnitude - Contagem.Primeira
	const Escuro: number = if Paredes == 0 then 0
		else math.min(0.98, math.lerp(Config.Sombra.Perto, Config.Sombra.Longe, Suavizar(Atras / Config.Sombra.Profundidade)) + (Paredes - 1) * Config.Sombra.Parede)
	const Lado: number = if Perto then 1 else Suavizar(math.min(Angulo, Foto.Abertura - Angulo) / Borda)
	const Fim: number = 1 - Suavizar((Distancia - Alcance * Config.Borda.Inicio) / (Alcance * (1 - Config.Borda.Inicio)))
	return Escurecer(math.lerp(Fora, Escuro, Lado * Fim))
end

const function Nivel(Coluna: number, Linha: number): number
	const Posicao: number = Linha * (Largura + 1) + Coluna
	const Conhecido: number = buffer.readu8(Niveis, Posicao)
	if Conhecido ~= Desconhecido then return Conhecido end
	const Valor: number = Calculo.Calcular(Coluna, Linha)
	buffer.writeu8(Niveis, Posicao, Valor)
	return Valor
end

-- false = bloco pronto
function Calculo.Resolver(Coluna: number, Linha: number, Tamanho: number): boolean
	const Noroeste: number = Nivel(Coluna, Linha)
	const Nordeste: number = Nivel(Coluna + Tamanho, Linha)
	const Sudoeste: number = Nivel(Coluna, Linha + Tamanho)
	const Sudeste: number = Nivel(Coluna + Tamanho, Linha + Tamanho)
	if Noroeste == Nordeste and Nordeste == Sudoeste and Sudoeste == Sudeste then
		for Fileira = Linha, Linha + Tamanho - 1 do
			buffer.fill(Calculo.Pixels, (Fileira * Largura + Coluna) * 4, Noroeste, Tamanho * 4)
		end
		return false
	end
	const Suave: boolean = math.max(Noroeste, Nordeste, Sudoeste, Sudeste) - math.min(Noroeste, Nordeste, Sudoeste, Sudeste) <= Config.Calculo.Tolerancia
	if Tamanho <= Foto.Parada or Suave then
		for Fileira = 0, Tamanho - 1 do
			const Fracao: number = (Fileira + 0.5) / Tamanho
			const Esquerda: number = math.lerp(Noroeste, Sudoeste, Fracao)
			const Direita: number = math.lerp(Nordeste, Sudeste, Fracao)
			for Ponto = 0, Tamanho - 1 do
				const Alfa: number = math.floor(math.lerp(Esquerda, Direita, (Ponto + 0.5) / Tamanho) + 0.5)
				buffer.writeu32(Calculo.Pixels, ((Linha + Fileira) * Largura + Coluna + Ponto) * 4, Alfa * 16843009)
			end
		end
		return not Suave and Tamanho > 1
	end
	const Metade: number = Tamanho // 2
	const Primeiro: boolean = Calculo.Resolver(Coluna, Linha, Metade)
	const Segundo: boolean = Calculo.Resolver(Coluna + Metade, Linha, Metade)
	const Terceiro: boolean = Calculo.Resolver(Coluna, Linha + Metade, Metade)
	const Quarto: boolean = Calculo.Resolver(Coluna + Metade, Linha + Metade, Metade)
	return Primeiro or Segundo or Terceiro or Quarto
end

function Calculo.Reiniciar()
	Foto.Amostras = 0
	buffer.fill(Niveis, 0, Desconhecido)
	table.clear(Fantasmas)
end

function Calculo.Limpar()
	buffer.fill(Calculo.Pixels, 0, 0)
	buffer.fill(Niveis, 0, Desconhecido)
	table.clear(Fantasmas)
end

return Calculo
