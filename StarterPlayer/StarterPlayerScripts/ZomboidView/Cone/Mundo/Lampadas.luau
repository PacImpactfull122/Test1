--!strict
--!native
--[[
	GameAnimeBase · Zero Interactive
	Essa base é da Zero Interactive. Criada pelo Jacket.

	Módulo:  StarterPlayer/StarterPlayerScripts/ZomboidView/Cone/Mundo/Lampadas.luau
	Docs:    Documentação/
]]

const Raiz = script:FindFirstAncestor("Cone")

const Tipos = require(Raiz.Nucleo.Tipos)
const Config = require(Raiz.Nucleo.Configuracoes)
const Estado = require(Raiz.Nucleo.Estado)

const Rastreio: Tipos.Rastreio = Estado.Rastreio
const Maximo: number = Config.Luz.Pocas

const Livro: Tipos.Livro = { Luzes = {}, Indice = {}, Total = 0, Pocas = {}, Acesas = 0 }
for Indice = 1, Maximo do
	Livro.Pocas[Indice] = { Centro = Vector3.zero, Raio = 0, Distancia = 0, Visivel = false }
end

const Lampadas = {}
Lampadas.Livro = Livro

function Lampadas.Rastrear(Descendente: Instance)
	if not Descendente:IsA("Light") then return end
	const Luz: Light = Descendente
	if Livro.Indice[Luz] or Livro.Total >= Config.Luz.Lampadas then return end
	Livro.Total += 1
	Livro.Luzes[Livro.Total] = Luz
	Livro.Indice[Luz] = Livro.Total
end

function Lampadas.Esquecer(Descendente: Instance)
	if not Descendente:IsA("Light") then return end
	const Luz: Light = Descendente
	const Posicao: number? = Livro.Indice[Luz]
	if not Posicao then return end
	const Ultima: Light? = Livro.Luzes[Livro.Total]
	if Ultima then
		Livro.Luzes[Posicao] = Ultima
		Livro.Indice[Ultima] = Posicao
	end
	Livro.Luzes[Livro.Total] = nil
	Livro.Indice[Luz] = nil
	Livro.Total -= 1
end

const function Onde(Luz: Light): Vector3?
	const Dono: Instance? = Luz.Parent
	if Dono and Dono:IsA("BasePart") then return Dono.Position end
	if Dono and Dono:IsA("Attachment") then return Dono.WorldPosition end
	return nil
end

const function Copiar(Origem: Tipos.Poca, Destino: Tipos.Poca)
	Destino.Centro = Origem.Centro
	Destino.Raio = Origem.Raio
	Destino.Distancia = Origem.Distancia
end

-- mais proximas
const function Inserir(Distancia: number, Centro: Vector3, Raio: number)
	if Livro.Acesas >= Maximo and Distancia >= Livro.Pocas[Maximo].Distancia then return end
	const Fim: number = math.min(Livro.Acesas + 1, Maximo)
	Livro.Acesas = Fim
	for Indice = Fim, 2, -1 do
		const Acima: Tipos.Poca = Livro.Pocas[Indice - 1]
		if Acima.Distancia <= Distancia then
			Livro.Pocas[Indice].Centro, Livro.Pocas[Indice].Raio, Livro.Pocas[Indice].Distancia = Centro, Raio, Distancia
			return
		end
		Copiar(Acima, Livro.Pocas[Indice])
	end
	Livro.Pocas[1].Centro, Livro.Pocas[1].Raio, Livro.Pocas[1].Distancia = Centro, Raio, Distancia
end

function Lampadas.Atualizar(Origem: Vector3)
	Livro.Acesas = 0
	Rastreio.Lampada = 0
	for Indice = 1, Livro.Total do
		const Luz: Light? = Livro.Luzes[Indice]
		if not Luz or not Luz.Enabled then continue end
		const Centro: Vector3? = Onde(Luz)
		if not Centro then continue end
		const Distancia: number = Vector3.new(Centro.X - Origem.X, 0, Centro.Z - Origem.Z).Magnitude
		const Alcance: number = math.max(Luz.Range, 1)
		const Forca: number = math.clamp(Luz.Brightness / Config.Luz.Brilho, 0, 1)
		Rastreio.Lampada = math.max(Rastreio.Lampada, math.clamp(1 - Distancia / Alcance, 0, 1) * Forca)
		if Distancia <= Rastreio.Alcance + Alcance then
			Inserir(Distancia, Centro, math.clamp(Alcance * Config.Luz.Fator, 4, 40))
		end
	end
end

function Lampadas.Limpar()
	table.clear(Livro.Luzes)
	table.clear(Livro.Indice)
	Livro.Total = 0
	Livro.Acesas = 0
end

return Lampadas
