--!strict
--!native
--!optimize 2

const RunService = game:GetService("RunService")
const Workspace = game:GetService("Workspace")
const CollectionService = game:GetService("CollectionService")

const Config = require(script.Nucleo.Configuracoes)
const Estado = require(script.Nucleo.Estado)
const Mascara = require(script.Desenho.Mascara)
const Exato = require(script.Desenho.Exato)
const Lampadas = require(script.Mundo.Lampadas)
const Ambiente = require(script.Mundo.Ambiente)
const Visao = require(script.Mundo.Visao)
const Entidades = require(script.Atores.Entidades)

const Jogador: Player = Estado.Jogador
const Camera: Camera = Estado.Camera
const Rastreio = Estado.Rastreio

const function GiroDoCorpo(Corpo: BasePart): number
	const Frente: Vector3 = Corpo.CFrame.LookVector
	return math.atan2(-Frente.X, -Frente.Z)
end

--atrasa do corpo
const function Girar(Corpo: BasePart, Aguia: boolean, Delta: number): number
	const Alvo: number = GiroDoCorpo(Corpo)
	if Rastreio.Pronto then
		const Velocidade: number = if Aguia then Config.Cone.Aguia.Giro else Config.Cone.Giro
		const Diferenca: number = (Alvo - Rastreio.Cone + math.pi) % (2 * math.pi) - math.pi
		Rastreio.Cone += Diferenca * (1 - math.exp(-Velocidade * Delta))
	else
		Rastreio.Cone = Alvo
		Rastreio.Pronto = true
	end
	return Rastreio.Cone
end

const function Abertura(Aguia: boolean): number
	const Graus: number = if Aguia then Config.Cone.Aguia.Graus else Config.Cone.Graus
	const Noite: number = math.lerp(Config.Cone.Noite, 1, Rastreio.Luz)
	const Interno: number = math.lerp(Config.Cone.Interno, 1, Rastreio.Sala)
	return math.rad(math.max(Config.Cone.Minimo, Graus * Noite * Interno))
end

const function Moveu(Corpo: BasePart, Giro: number, Aguia: boolean): boolean
	const Posicao: Vector3 = Corpo.Position
	const Margem: number = Config.Calculo.Movimento
	return math.abs(Posicao.X - Rastreio.Posicao.X) > Margem or math.abs(Posicao.Z - Rastreio.Posicao.Z) > Margem
		or math.abs((Giro - Rastreio.Giro + math.pi) % (2 * math.pi) - math.pi) > Config.Calculo.Giro
		or math.abs(Camera.CFrame.Position.Y - Rastreio.Camera.Y) > Config.Calculo.Zoom or Aguia ~= Rastreio.Aguia
end

const function Atualizar(Delta: number)
	const Personagem: Model? = Jogador.Character
	const Humanoide: Humanoid? = Personagem and Personagem:FindFirstChildOfClass("Humanoid")
	const Corpo: Instance? = Personagem and Personagem:FindFirstChild("HumanoidRootPart")
	if not Personagem or not Humanoide or not Corpo or not Corpo:IsA("BasePart") then return end

	if Rastreio.Personagem ~= Personagem then
		Rastreio.Personagem = Personagem
		Entidades.Sujo = true
	end
	Rastreio.Agora += Delta
	Mascara.Seguir()
	Rastreio.Fatia = (Rastreio.Fatia + 1) % Config.Entidade.Fatias
	Entidades.Metas(Corpo, Rastreio.Fatia)
	if Entidades.Sujo then Entidades.Filtrar() end

	const Aguia: boolean = Jogador:GetAttribute("EagleEyed") == true
	Rastreio.Lampadas += Delta
	if Rastreio.Lampadas >= 1 / Config.Luz.Taxa then
		Rastreio.Lampadas = 0
		Lampadas.Atualizar(Corpo.Position)
	end
	Rastreio.Sonda += Delta
	if Rastreio.Sonda >= 1 / Config.Sonda.Taxa then
		Rastreio.Sonda = 0
		Ambiente.Medir(Corpo)
	end
	Ambiente.Alisar(Delta)
	Rastreio.Luz += (math.max(Ambiente.Dia(), Rastreio.Lampada) - Rastreio.Luz) * (1 - math.exp(-Config.Luz.Velocidade * Delta))

	const Giro: number = Girar(Corpo, Aguia, Delta)

	Rastreio.Mascara += Delta
	Rastreio.Parado += Delta
	if Rastreio.Etapa == 1 then
		const Terminou: boolean = Exato.Passo()
		if Exato.Pronto then
			Mascara.Mostrar(Exato.Pixels, Exato.Ponto, Exato.Ancora)
			Exato.Pronto = false
		end
		if Terminou then Rastreio.Etapa = 0 end
	end
	-- so se mexeu
	if Rastreio.Mascara >= 1 / Config.Calculo.Taxa
		and ((Rastreio.Etapa == 0 and (Moveu(Corpo, Giro, Aguia) or Rastreio.Parado >= Config.Calculo.Parado))
			or (Rastreio.Etapa == 1 and Exato.Passada >= Config.Calculo.Trocar and Moveu(Corpo, Giro, Aguia))) then
		Rastreio.Mascara = 0
		Rastreio.Parado = 0
		Rastreio.Posicao = Corpo.Position
		Rastreio.Camera = Camera.CFrame.Position
		Rastreio.Giro = Giro
		Rastreio.Aguia = Aguia
		Visao.Atualizar(Corpo, Humanoide, Giro, Abertura(Aguia))
		Exato.Iniciar()
		Rastreio.Etapa = 1
	end

	Entidades.Esmaecer(Delta)
end

const function Parar()
	RunService:UnbindFromRenderStep("Cone")
	for _, Conexao in Estado.Conexoes do Conexao:Disconnect() end
	table.clear(Estado.Conexoes)
	Entidades.Limpar()
	Visao.Limpar()
	Exato.Limpar()
	Lampadas.Limpar()
	Ambiente.Limpar()
	Mascara.Destruir()
end

for _, Descendente in Workspace:GetDescendants() do
	Entidades.Rastrear(Descendente)
	Lampadas.Rastrear(Descendente)
end
table.insert(Estado.Conexoes, Workspace.DescendantAdded:Connect(Entidades.Rastrear))
for _, Item in CollectionService:GetTagged(Config.Entidade.Etiqueta) do Entidades.Etiquetada(Item) end
table.insert(Estado.Conexoes, CollectionService:GetInstanceAddedSignal(Config.Entidade.Etiqueta):Connect(Entidades.Etiquetada))
table.insert(Estado.Conexoes, Workspace.DescendantAdded:Connect(Lampadas.Rastrear))
table.insert(Estado.Conexoes, Workspace.DescendantRemoving:Connect(Lampadas.Esquecer))
table.insert(Estado.Conexoes, script.Destroying:Connect(Parar))

RunService:BindToRenderStep("Cone", Enum.RenderPriority.Camera.Value + 2, Atualizar)
