--!strict
--!native
--[[
	GameAnimeBase · Zero Interactive
	Essa base é da Zero Interactive. Criada pelo Jacket.

	Módulo:  StarterPlayer/StarterPlayerScripts/ZomboidView/Cone/Mundo/Ambiente.luau
	Docs:    Documentação/
]]

const Raiz = script:FindFirstAncestor("Cone")

const Tipos = require(Raiz.Nucleo.Tipos)
const Config = require(Raiz.Nucleo.Configuracoes)
const Estado = require(Raiz.Nucleo.Estado)

const Lighting = game:GetService("Lighting")
const Workspace = game:GetService("Workspace")

const Rastreio: Tipos.Rastreio = Estado.Rastreio
const Sonda: Tipos.Sonda = { Soma = 0 }

const Ambiente = {}

const function Degrau(Inicio: number, Fim: number, Valor: number): number
	const Fracao: number = math.clamp((Valor - Inicio) / (Fim - Inicio), 0, 1)
	return Fracao * Fracao * (3 - 2 * Fracao)
end

function Ambiente.Clima(): number
	const Ar: Atmosphere? = Lighting:FindFirstChildOfClass("Atmosphere")
	const Densidade: number = if Ar then Ar.Density else 0
	const Neblina: number = if Lighting.FogEnd < 5000 then 1 - Lighting.FogEnd / 5000 else 0
	return math.clamp(math.max(Densidade * Config.Neblina.Peso, Neblina), 0, 1)
end

function Ambiente.Dia(): number
	const Hora: number = Lighting.ClockTime
	return Degrau(5, 7.5, Hora) * (1 - Degrau(17.5, 20, Hora))
end

-- area livre
function Ambiente.Medir(Corpo: BasePart)
	const Origem: Vector3 = Corpo.Position + Vector3.yAxis * Config.Sonda.Altura
	const Raios: number = Config.Sonda.Raios
	const Alcance: number = Config.Sonda.Alcance
	Sonda.Soma = 0
	for Indice = 0, Raios - 1 do
		const Angulo: number = Indice / Raios * 2 * math.pi
		const Acerto: RaycastResult? = Workspace:Raycast(Origem, Vector3.new(math.cos(Angulo) * Alcance, 0, math.sin(Angulo) * Alcance), Estado.Raios)
		const Livre: number = if Acerto then Acerto.Distance / Alcance else 1
		Sonda.Soma += Livre * Livre
	end
	const Teto: boolean = Workspace:Raycast(Origem, Vector3.new(0, Config.Sonda.Teto, 0), Estado.Raios) ~= nil
	const Aberta: number = Degrau(Config.Sonda.Fechada, Config.Sonda.Aberta, Sonda.Soma / Raios)
	Rastreio.Alvo = if Teto then Aberta else 1 - (1 - Aberta) * Config.Sonda.Lado
end

--fecha rapido
function Ambiente.Alisar(Delta: number)
	const Velocidade: number = if Rastreio.Alvo < Rastreio.Sala then Config.Sonda.Fechar else Config.Sonda.Abrir
	Rastreio.Sala += (Rastreio.Alvo - Rastreio.Sala) * (1 - math.exp(-Velocidade * Delta))
end

function Ambiente.Limpar()
	Sonda.Soma = 0
end

return Ambiente
