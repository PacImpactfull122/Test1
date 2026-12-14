--!strict

export type Rastreio = {
	Mascara: number,
	Parado: number,
	Agora: number,
	Etapa: number,
	Fatia: number,
	Cone: number,
	Pronto: boolean,
	Alcance: number,
	Luz: number,
	Sala: number,
	Alvo: number,
	Sonda: number,
	Lampada: number,
	Lampadas: number,
	Personagem: Model?,
	Posicao: Vector3,
	Camera: Vector3,
	Giro: number,
	Aguia: boolean,
}

export type Poca = { Centro: Vector3, Raio: number, Distancia: number, Visivel: boolean }

export type Livro = {
	Luzes: { [number]: Light? },
	Indice: { [Light]: number },
	Total: number,
	Pocas: { Poca },
	Acesas: number,
}

export type Sonda = { Soma: number }

return table.freeze({})
