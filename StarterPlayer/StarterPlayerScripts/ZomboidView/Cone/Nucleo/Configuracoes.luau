--!strict

return table.freeze({
	--  giro
	Cone = table.freeze({
		Graus = 110, Minimo = 30, Giro = 14, Noite = 0.7, Interno = 0.45,
		Aguia = table.freeze({ Graus = 135, Giro = 22 }),
	}),

	Alcance = table.freeze({ Minimo = 55, Maximo = 600, Folga = 1.1, Noite = 0.55, Interno = 0.6, Percepcao = 2 }),
	Olho = 4.4,
	Fantasma = 0.5,
	Colisao = false,

	--lampadas e pocas de luz
	Luz = table.freeze({ Velocidade = 3, Taxa = 5, Brilho = 2, Lampadas = 128, Pocas = 4, Fator = 0.7 }),

	-- area livre em volta do jogador
	Sonda = table.freeze({
		Raios = 32, Altura = 1.4, Alcance = 30, Fechada = 0.05, Aberta = 0.5, Teto = 40, Taxa = 8, Fechar = 6, Abrir = 1.5, Lado = 0.35,
	}),
	Neblina = table.freeze({ Peso = 2, Escurece = 0.35, Encurta = 0.55 }),

	-- imagem da sombra
	Mascara = table.freeze({ Largura = 768, Altura = 432, Margem = 0.08 }),

	-- sombras
	Fora = table.freeze({ Perto = 0.3, Longe = 0.42 }),
	Sombra = table.freeze({ Perto = 0.36, Longe = 0.58, Parede = 0.04, Paredes = 3, Profundidade = 14 }),
	Escuro = table.freeze({ Noite = 1, Dia = 0.52 }),
	Borda = table.freeze({ Graus = 7, Inicio = 0.3 }),

	-- calc imagem
	Calculo = table.freeze({
		Bloco = 16, Tolerancia = 14, Raio = 3000, Tempo = 0.006, Mostrar = 3, Trocar = 4, Parado = 4,
		Taxa = 15, Movimento = 0.3, Giro = 0.02, Zoom = 0.3,
	}),

	-- entidades
	Entidade = table.freeze({
		Fatias = 4, Etiqueta = "Seeable", Raio = 1.2, Andar = 10, Tentativa = 0.25, Velocidade = 24, Margem = 0.002, Corte = 1.3,
	}),
})
