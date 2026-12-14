--!strict
--!native

const Players = game:GetService("Players")
const Workspace = game:GetService("Workspace")

const Raiz = script:FindFirstAncestor("Cone")

const Tipos = require(Raiz.Nucleo.Tipos)
const Config = require(Raiz.Nucleo.Configuracoes)

const Raios: RaycastParams = RaycastParams.new()
Raios.FilterType = Enum.RaycastFilterType.Exclude
Raios.RespectCanCollide = Config.Colisao

const Rastreio: Tipos.Rastreio = {
	Mascara = 0, Parado = 0, Agora = 0, Etapa = 0, Fatia = 0, Cone = 0, Pronto = false,
	Alcance = Config.Alcance.Minimo, Luz = 1, Sala = 1, Alvo = 1, Sonda = 0, Lampada = 0, Lampadas = 0,
	Personagem = nil, Posicao = Vector3.zero, Camera = Vector3.zero, Giro = 0, Aguia = false,
}

const Estado = {
	Jogador = Players.LocalPlayer,
	Camera = Workspace.CurrentCamera :: Camera,
	Largura = Config.Mascara.Largura,
	Altura = Config.Mascara.Altura,
	Raios = Raios,
	Filtro = {} :: { Instance },
	Conexoes = {} :: { RBXScriptConnection },
	Rastreio = Rastreio,
}

return table.freeze(Estado)
