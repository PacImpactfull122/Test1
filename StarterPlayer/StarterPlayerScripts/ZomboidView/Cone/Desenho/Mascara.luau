--!strict
--!native

const Raiz = script:FindFirstAncestor("Cone")

const Config = require(Raiz.Nucleo.Configuracoes)
const Estado = require(Raiz.Nucleo.Estado)

const AssetService = game:GetService("AssetService")

type Ligacao = { Imagem: EditableImage?, Tela: ScreenGui?, Rotulo: ImageLabel? }
type Ancora = { Ponto: Vector3, Tela: Vector2, Deslocamento: Vector2 }

const Camera: Camera = Estado.Camera
const Margem: number = Config.Mascara.Margem
const Tamanho: Vector2 = Vector2.new(Estado.Largura, Estado.Altura)
const Repouso: UDim2 = UDim2.fromScale(-Margem, -Margem)

const Ligacao: Ligacao = { Imagem = nil, Tela = nil, Rotulo = nil }
const Ancora: Ancora = { Ponto = Vector3.zero, Tela = Vector2.zero, Deslocamento = Vector2.zero }

const Mascara = {}
Mascara.Pronto = false

const function Abrir(): boolean
	const Criou: boolean = pcall(function()
		Ligacao.Imagem = AssetService:CreateEditableImage({ Size = Tamanho })
	end)
	const Imagem: EditableImage? = Ligacao.Imagem
	if not Criou or not Imagem then return false end
	const Tela: ScreenGui = Instance.new("ScreenGui")
	Tela.Name = "Sombra"
	Tela.IgnoreGuiInset = true
	Tela.DisplayOrder = -10
	Tela.ResetOnSpawn = false
	const Rotulo: ImageLabel = Instance.new("ImageLabel")
	Rotulo.Name = "Imagem"
	Rotulo.Size = UDim2.fromScale(1 + 2 * Margem, 1 + 2 * Margem)
	Rotulo.Position = Repouso
	Rotulo.BackgroundTransparency = 1
	Rotulo.BorderSizePixel = 0
	Rotulo.Active = false
	Rotulo.ImageColor3 = Color3.new(0, 0, 0)
	Rotulo.ImageContent = Content.fromObject(Imagem)
	Rotulo.Parent = Tela
	Tela.Parent = Estado.Jogador:WaitForChild("PlayerGui")
	Ligacao.Tela = Tela
	Ligacao.Rotulo = Rotulo
	return true
end

function Mascara.Seguir()
	const Rotulo: ImageLabel? = Ligacao.Rotulo
	if not Mascara.Pronto or not Rotulo then return end
	const Tela: Vector3 = Camera:WorldToViewportPoint(Ancora.Ponto)
	const Deslocamento: Vector2 = Vector2.new(math.round(Tela.X - Ancora.Tela.X), math.round(Tela.Y - Ancora.Tela.Y))
	if Deslocamento == Ancora.Deslocamento then return end
	Ancora.Deslocamento = Deslocamento
	Rotulo.Position = UDim2.new(-Margem, Deslocamento.X, -Margem, Deslocamento.Y)
end

function Mascara.Mostrar(Pixels: buffer, Ponto: Vector3, Tela: Vector2): boolean
	const Imagem: EditableImage? = Ligacao.Imagem
	const Rotulo: ImageLabel? = Ligacao.Rotulo
	if not Mascara.Pronto or not Imagem or not Rotulo then return false end
	if not pcall(Imagem.WritePixelsBuffer, Imagem, Vector2.zero, Tamanho, Pixels) then
		Mascara.Pronto = false
		const Janela: ScreenGui? = Ligacao.Tela
		if Janela then Janela.Enabled = false end
		return false
	end
	Ancora.Ponto = Ponto
	Ancora.Tela = Tela
	Ancora.Deslocamento = Vector2.zero
	Rotulo.Position = Repouso
	return true
end

function Mascara.Destruir()
	Mascara.Pronto = false
	const Janela: ScreenGui? = Ligacao.Tela
	if Janela then Janela:Destroy() end
	Ligacao.Tela = nil
	Ligacao.Rotulo = nil
	const Imagem: EditableImage? = Ligacao.Imagem
	if Imagem then Imagem:Destroy() end
	Ligacao.Imagem = nil
end

Mascara.Pronto = Abrir()

return Mascara
