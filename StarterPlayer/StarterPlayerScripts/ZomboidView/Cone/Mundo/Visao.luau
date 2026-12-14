--!strict
--!native
--[[
	GameAnimeBase · Zero Interactive
	Essa base é da Zero Interactive. Criada pelo Jacket.

	Módulo:  StarterPlayer/StarterPlayerScripts/ZomboidView/Cone/Mundo/Visao.luau
	Docs:    Documentação/
]]

const Raiz = script:FindFirstAncestor("Cone")

const Config = require(Raiz.Nucleo.Configuracoes)
const Estado = require(Raiz.Nucleo.Estado)
const Lampadas = require(Raiz.Mundo.Lampadas)
const Ambiente = require(Raiz.Mundo.Ambiente)
const Calculo = require(Raiz.Desenho.Calculo)

type Cone = { Pe: Vector3, Esquerda: number, Abertura: number, Alcance: number }

const Camera: Camera = Estado.Camera
const Rastreio = Estado.Rastreio
const Cone: Cone = { Pe = Vector3.zero, Esquerda = 0, Abertura = 0, Alcance = 0 }

const Visao = {}
Visao.Cone = Cone

const function Olho(): Vector3
	return Cone.Pe + Vector3.yAxis * Config.Olho
end

const function Chao(Canto: Vector2): number
	const Raio: Ray = Camera:ViewportPointToRay(Canto.X, Canto.Y)
	if Raio.Direction.Y > -1e-4 then return Config.Alcance.Maximo end
	const Ponto: Vector3 = Raio.Origin + Raio.Direction * ((Cone.Pe.Y - Raio.Origin.Y) / Raio.Direction.Y)
	return Vector3.new(Ponto.X - Cone.Pe.X, 0, Ponto.Z - Cone.Pe.Z).Magnitude
end

const function Ajustar(): number
	const Tela: Vector2 = Camera.ViewportSize
	const Longe: number = math.max(Chao(Vector2.zero), Chao(Vector2.new(Tela.X, 0)), Chao(Vector2.new(0, Tela.Y)), Chao(Tela))
	return math.clamp(Longe * Config.Alcance.Folga, Config.Alcance.Minimo, Config.Alcance.Maximo)
end

const function Livre(Ponto: Vector3): boolean
	const Origem: Vector3 = Olho()
	const Diferenca: Vector3 = Vector3.new(Ponto.X, Origem.Y, Ponto.Z) - Origem
	if Diferenca.Magnitude <= 1.5 then return true end
	return Calculo.Rastrear(Origem, Diferenca - Diferenca.Unit * 1.5) == nil
end

function Visao.Atualizar(Corpo: BasePart, Humanoide: Humanoid, Giro: number, Abertura: number)
	const Posicao: Vector3 = Corpo.Position
	Cone.Pe = Vector3.new(Posicao.X, Posicao.Y - (Humanoide.HipHeight + Corpo.Size.Y / 2), Posicao.Z)
	Cone.Esquerda = Giro - Abertura / 2
	Cone.Abertura = Abertura
	const Alcance: number = math.lerp(Config.Alcance.Noite, 1, Rastreio.Luz) * math.lerp(Config.Alcance.Interno, 1, Rastreio.Sala)
		* (1 - Config.Neblina.Encurta * Ambiente.Clima())
	Cone.Alcance = math.max(Ajustar() * Alcance, Config.Alcance.Percepcao * 3)
	Rastreio.Alcance = Cone.Alcance
	for Indice = 1, Lampadas.Livro.Acesas do
		const Poca = Lampadas.Livro.Pocas[Indice]
		Poca.Visivel = Livre(Poca.Centro)
	end
end

--poca
function Visao.Iluminado(Posicao: Vector3): boolean
	const Altura: number = Olho().Y
	for Indice = 1, Lampadas.Livro.Acesas do
		const Poca = Lampadas.Livro.Pocas[Indice]
		if not Poca.Visivel then continue end
		const Lampada: Vector3 = Vector3.new(Poca.Centro.X, Altura, Poca.Centro.Z)
		const Diferenca: Vector3 = Vector3.new(Posicao.X, Altura, Posicao.Z) - Lampada
		if Diferenca.Magnitude > Poca.Raio then continue end
		if Calculo.Rastrear(Lampada, Diferenca) == nil and Livre(Posicao) then return true end
	end
	return false
end

function Visao.Limpar()
	for _, Poca in Lampadas.Livro.Pocas do Poca.Visivel = false end
end

return table.freeze(Visao)
