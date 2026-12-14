--!strict
--!native
--[[
	GameAnimeBase · Zero Interactive
	Essa base é da Zero Interactive. Criada pelo Jacket.

	Módulo:  StarterPlayer/StarterPlayerScripts/ZomboidView/Cone/Atores/Entidades.luau
	Docs:    Documentação/
]]

const Raiz = script:FindFirstAncestor("Cone")

const Config = require(Raiz.Nucleo.Configuracoes)
const Estado = require(Raiz.Nucleo.Estado)
const Visao = require(Raiz.Mundo.Visao)
const Exato = require(Raiz.Desenho.Exato)

const Players = game:GetService("Players")
const Workspace = game:GetService("Workspace")

type Efeito = ParticleEmitter | Trail | Beam | Light | Highlight | Fire | Smoke | Sparkles | BillboardGui
-- escondido ate meta
type Entidade = {
	Modelo: Instance, Indice: number, Corpo: BasePart?, Humanoide: Humanoid?, Nome: Enum.HumanoidDisplayDistanceType?,
	Partes: { BasePart }, Decalques: { Decal }, Efeitos: { Efeito }, Conexoes: { RBXScriptConnection },
	Escondido: number, Meta: number, Aplicado: number, Perto: boolean, Refazer: boolean, Apagado: boolean, Tentativa: number,
}

const Rastreio = Estado.Rastreio
const Lista: { Entidade } = {}
const PorModelo: { [Instance]: Entidade } = {}
const Originais: { [Efeito]: boolean } = {}

const Entidades = {}
Entidades.Sujo = true

const function EhEfeito(Item: Instance): boolean
	return Item:IsA("ParticleEmitter") or Item:IsA("Trail") or Item:IsA("Beam") or Item:IsA("Light")
		or Item:IsA("Highlight") or Item:IsA("Fire") or Item:IsA("Smoke") or Item:IsA("Sparkles") or Item:IsA("BillboardGui")
end

const function CorpoDe(Item: Instance): BasePart?
	if Item:IsA("BasePart") then return Item end
	if not Item:IsA("Model") then return nil end
	return (Item:FindFirstChild("HumanoidRootPart") or Item.PrimaryPart or Item:FindFirstChildWhichIsA("BasePart", true)) :: BasePart?
end

const function Coletar(Entidade: Entidade)
	const Modelo: Instance = Entidade.Modelo
	Entidade.Corpo = CorpoDe(Modelo)
	Entidade.Humanoide = Modelo:FindFirstChildOfClass("Humanoid")
	if Entidade.Humanoide and not Entidade.Apagado then Entidade.Nome = Entidade.Humanoide.DisplayDistanceType end
	table.clear(Entidade.Partes)
	table.clear(Entidade.Decalques)
	table.clear(Entidade.Efeitos)
	if Modelo:IsA("BasePart") then table.insert(Entidade.Partes, Modelo) end
	for _, Descendente in Modelo:GetDescendants() do
		if Descendente:IsA("BasePart") then
			table.insert(Entidade.Partes, Descendente)
		elseif Descendente:IsA("Decal") then
			table.insert(Entidade.Decalques, Descendente)
		elseif EhEfeito(Descendente) then
			const Item: Efeito = (Descendente :: unknown) :: Efeito
			if Originais[Item] == nil then Originais[Item] = Item.Enabled end
			table.insert(Entidade.Efeitos, Item)
		end
	end
	Entidade.Refazer = false
end

--so na metade
const function Aplicar(Entidade: Entidade, Escondido: number)
	for _, Parte in Entidade.Partes do Parte.LocalTransparencyModifier = Escondido end
	for _, Decalque in Entidade.Decalques do Decalque.LocalTransparencyModifier = Escondido end
	const Apagado: boolean = Escondido >= 0.5
	if Entidade.Apagado ~= Apagado then
		Entidade.Apagado = Apagado
		for _, Item in Entidade.Efeitos do Item.Enabled = not Apagado and Originais[Item] ~= false end
		if Entidade.Humanoide and Entidade.Nome then
			Entidade.Humanoide.DisplayDistanceType = if Apagado then Enum.HumanoidDisplayDistanceType.None else Entidade.Nome
		end
	end
	Entidade.Aplicado = Escondido
end

const function Soltar(Entidade: Entidade)
	Aplicar(Entidade, 0)
	for _, Conexao in Entidade.Conexoes do Conexao:Disconnect() end
	for _, Item in Entidade.Efeitos do Originais[Item] = nil end
	const Ultima: Entidade = Lista[#Lista]
	Lista[Entidade.Indice] = Ultima
	Ultima.Indice = Entidade.Indice
	Lista[#Lista] = nil
	PorModelo[Entidade.Modelo] = nil
	Entidades.Sujo = true
end

const function Adquirir(Modelo: Instance)
	const Entidade: Entidade = {
		Modelo = Modelo, Indice = #Lista + 1, Corpo = nil, Humanoide = nil, Nome = nil,
		Partes = {}, Decalques = {}, Efeitos = {}, Conexoes = {},
		--nasce escondida
		Escondido = 1, Meta = 1, Aplicado = 0, Perto = false, Refazer = false, Apagado = false, Tentativa = 0,
	}
	Lista[Entidade.Indice] = Entidade
	PorModelo[Modelo] = Entidade
	Coletar(Entidade)
	const function Marcar() Entidade.Refazer = true end
	table.insert(Entidade.Conexoes, Modelo.DescendantAdded:Connect(Marcar))
	table.insert(Entidade.Conexoes, Modelo.DescendantRemoving:Connect(Marcar))
	table.insert(Entidade.Conexoes, Modelo.AncestryChanged:Connect(function()
		if not Modelo:IsDescendantOf(Workspace) then Soltar(Entidade) end
	end))
	Entidades.Sujo = true
end

function Entidades.Rastrear(Descendente: Instance)
	if not Descendente:IsA("Humanoid") then return end
	const Modelo: Instance? = Descendente.Parent
	if not Modelo or not Modelo:IsA("Model") or PorModelo[Modelo] then return end
	if Players:GetPlayerFromCharacter(Modelo) == Estado.Jogador then return end
	Adquirir(Modelo)
end

function Entidades.Etiquetada(Item: Instance)
	if PorModelo[Item] or not (Item:IsA("Model") or Item:IsA("BasePart")) then return end
	Adquirir(Item)
end

-- so as perto, filtro grande pesa
function Entidades.Filtrar()
	table.clear(Estado.Filtro)
	const Proprio: Model? = Estado.Jogador.Character
	if Proprio then table.insert(Estado.Filtro, Proprio) end
	for _, Entidade in Lista do
		if Entidade.Perto then table.insert(Estado.Filtro, Entidade.Modelo) end
	end
	Estado.Raios.FilterDescendantsInstances = Estado.Filtro
	Entidades.Sujo = false
end

function Entidades.Metas(Corpo: BasePart, Fatia: number)
	const Origem: Vector3 = Corpo.Position
	for Indice = Fatia + 1, #Lista, Config.Entidade.Fatias do
		const Entidade: Entidade = Lista[Indice]
		const Alvo: BasePart? = Entidade.Corpo
		if not Alvo or Alvo.Parent == nil then
			if Entidade.Tentativa <= Rastreio.Agora then
				Entidade.Refazer = true
				Entidade.Tentativa = Rastreio.Agora + Config.Entidade.Tentativa
			end
			continue
		end
		const Posicao: Vector3 = Alvo.Position
		const Perto: boolean = Vector3.new(Posicao.X - Origem.X, 0, Posicao.Z - Origem.Z).Magnitude <= Rastreio.Alcance * Config.Entidade.Corte
		if Perto ~= Entidade.Perto then
			Entidade.Perto = Perto
			Entidades.Sujo = true
		end
		const Escondida: boolean = if math.abs(Posicao.Y - Origem.Y) > Config.Entidade.Andar then true
			elseif Visao.Iluminado(Posicao) then false
			else not Exato.Ve(Posicao, Config.Entidade.Raio)
		Entidade.Meta = if Escondida then 1 else 0
	end
end

function Entidades.Esmaecer(Delta: number)
	const Fracao: number = 1 - math.exp(-Config.Entidade.Velocidade * Delta)
	for _, Entidade in Lista do
		if Entidade.Refazer then Coletar(Entidade) end
		if Entidade.Escondido == Entidade.Meta and Entidade.Aplicado == Entidade.Meta then continue end
		Entidade.Escondido = math.lerp(Entidade.Escondido, Entidade.Meta, Fracao)
		if math.abs(Entidade.Escondido - Entidade.Aplicado) > Config.Entidade.Margem then Aplicar(Entidade, Entidade.Escondido) end
	end
end

function Entidades.Limpar()
	for Indice = #Lista, 1, -1 do Soltar(Lista[Indice]) end
	table.clear(PorModelo)
	table.clear(Estado.Filtro)
end

return Entidades
