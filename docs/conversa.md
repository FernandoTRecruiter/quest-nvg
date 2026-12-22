# Conversa que deu origem ao projeto (2026-12-22)

Registro da conversa com o Claude. As mensagens do usuário estão quase literais; as respostas estão resumidas nos
pontos que importam para o projeto.

---

## 1. A ideia

**Usuário:**
> Falando de Meta Quest 3, estou pensando em usar ele como óculos de visão noturna para jogos de airsoft. Vi que ele
> tem um overlay muito bom e consegue enxergar luz IR. Mas não consegui achar muito na internet pessoas testando o
> mesmo. Se eu for usar, iria precisar talvez criar um aplicativo que faz ele se tornar um óculos de visão noturna,
> talvez aumentando a capacidade da câmera de enxergar luz no escuro e também deixando eu usar ele sem pedir um espaço
> para jogo ou abrindo menus aleatórios. Consegue me ajudar a pensar sobre?

**Resposta (resumo):**
- Segundo relatos da comunidade, o passthrough do Quest 3 usa as 2 câmeras coloridas. As 4 câmeras monocromáticas,
  que veem IR, servem só para o rastreamento e o sistema não mostra a imagem delas. O Quest 1, o Quest 2 e o Rift S
  faziam passthrough com as câmeras monocromáticas e por isso mostravam IR. O vídeo que o usuário viu provavelmente
  era de um Quest 2.
- A Passthrough Camera API da Meta só libera para apps as 2 câmeras coloridas.
- Luz: a Meta recomenda pelo menos 50 lux para o passthrough colorido. Lua cheia dá uns 0,1 a 0,3 lux (200 a 500x
  menos). Ganho digital só aumenta o granulado.
- O Quest 3 não tem iluminadores IR (o 3S tem), então perde o rastreamento no escuro.
- O limite do espaço de jogo dá pra desligar: modo desenvolvedor e a flag `com.oculus.feature.BOUNDARYLESS_APP` no
  manifesto do APK.
- Pontos de airsoft levantados: proteção contra impacto, visão periférica, mira, peso e bateria.
- Alternativas citadas: NVG digital pronto (tipo NVG10/NVG30), NVG digital feito em casa (sensor STARVIS + IR
  850 nm + micro OLED), Quest 2 usado + iluminador IR.
- Sugestão de teste rápido: apontar um controle de TV para o headset com o passthrough ligado.

## 2. Primeiro teste e as objeções

**Usuário** (com o print do teste, salvo em [img/teste-1-lanterna-barata.png](img/teste-1-lanterna-barata.png)):
> Essa imagem é eu testando uma lanterna IR. Tu consegue ver o borrão roxo da luz, mas pode ser que pega fraco então
> a luz, é isso?
>
> Sobre usar o Quest no jogo, eu não vejo problema porque outros óculos de visão noturna são tão grandes quanto, então
> atrapalham bem mais. Sobre o impacto, eu comprei uma capa protetora reforçada de borracha para o Quest 3 e instalei
> lentes de acrílico na frente das câmeras para proteger.
>
> Acha mesmo que não consigo, talvez com uma lanterna boa, enxergar no escuro pelo passthrough? Mesmo criando um APK
> que ative as funções e melhore a captação de luz? Estou estudando essa alternativa porque alguns óculos de NVG estão
> na casa de R$ 10 mil e não são tão bons quanto o Quest 3 na questão de frequência e atualização.

**Resposta (resumo):**
- Correção: o borrão roxo é IR, sim. As câmeras coloridas captam IR fraco porque o filtro corta-IR deixa vazar um
  pouco. Aparece roxo por causa do processamento de cor (mesmo efeito do LED do controle de TV no celular).
- Teste para separar luz de reflexo: mover o facho. Se o borrão anda junto, é a superfície iluminada.
- Física: a luz no alvo cai com o quadrado da distância (5 m: 100x menos que a 50 cm; 10 m: 400x; 20 m: 1.600x).
  Palpite: CQB e ambiente fechado (3 a 10 m) promissor, campo aberto difícil. Precisa testar.
- O que o APK consegue: imagem das câmeras pela API (até 60 Hz, até 1728x1728, 20 a 40 ms de captura), ganho mais
  agressivo, imagem preto e branco somando os canais, redução de ruído, desligar o limite do espaço de jogo.
- O que não consegue: usar as câmeras de rastreamento, tirar o filtro IR, criar luz. Controle manual de exposição/ISO:
  não confirmado.
- Bônus: a lanterna IR presa no headset também ilumina as câmeras de rastreamento, que veem IR bem. Isso ajuda o
  rastreamento no escuro.
- Cuidados: preferir 850 nm a 940 nm; montar a lanterna longe das câmeras (senão vira clarão no acrílico); IR forte
  de perto pode machucar o olho; quem tem NVG vê o iluminador; acrílico quebra em lascas, policarbonato aguenta mais.
- Plano sugerido: teste de distâncias sem código → APK de diagnóstico → APK de NVG.

## 3. Confirmação e pedido do projeto

**Usuário:**
> Sim, dá para ver que a luz IR acompanha normal. Sobre estar forte ou não, pode ser a lanterna, que é uma lanterna bem
> vagabunda. Vou testar com uma lanterna boa primeiro. Mas tu pode fazer uma pesquisa e analisar a oportunidade de meu
> APK conseguir aproveitar o máximo do potencial do Quest para essa tarefa. Salva essa conversa e esquema no nosso
> GitHub como projeto privado chamado quest NVG.

**Resultado:**
- Confirmado: o borrão acompanha o facho. É luz IR iluminando a superfície, não reflexo.
- Este repositório foi criado com a pesquisa ([pesquisa.md](pesquisa.md)) e o plano ([plano.md](plano.md)).

## Decisões do usuário

- O tamanho do Quest não é problema (NVGs também são grandes).
- Proteção: capa de borracha reforçada e lentes de acrílico na frente das câmeras.
- Próximo passo do usuário: testar com uma lanterna IR boa.
- Objetivo: um APK que aproveite o máximo do Quest 3 para visão noturna, sem pedir espaço de jogo e sem menus no meio.
