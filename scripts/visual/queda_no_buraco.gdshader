shader_type canvas_item;
render_mode unshaded;
// Esconde a parte do BIT que já afundou abaixo do chão. Ela só aparece onde,
// na tela, há a boca de um buraco na frente dela.

uniform bool caindo = false;
// Onde o BIT toca o chão, na tela. Abaixo desta linha, ele está afundado.
uniform vec2 pe;
// O ladrilho (coluna, linha) do buraco em que ele cai.
uniform vec2 ladrilho;
// Os 3 x 3 ladrilhos em volta, um bit cada: 1 é buraco.
uniform int buracos = 0;

const float LADRILHO = 16.0;

varying vec2 tela;

void vertex() {
	tela = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	if (caindo && tela.y > pe.y) {
		// O ponto do chão que a câmera vê neste pixel.
		vec2 chao = vec2(tela.y + tela.x * 0.5, tela.y - tela.x * 0.5);
		vec2 vizinho = floor(chao / LADRILHO) - ladrilho;
		bool na_boca = false;
		if (abs(vizinho.x) <= 1.0 && abs(vizinho.y) <= 1.0) {
			int i = int(vizinho.y + 1.0) * 3 + int(vizinho.x + 1.0);
			na_boca = ((buracos >> i) & 1) == 1;
		}
		if (!na_boca) {
			COLOR.a = 0.0;
		}
	}
}
