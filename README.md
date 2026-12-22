# Quest NVG

Usar o **Meta Quest 3** como óculos de visão noturna em jogos de airsoft, com um APK próprio que tira
o máximo das câmeras do headset (e, se precisar, de uma câmera USB externa).

Projeto pessoal e privado. Começou em 2026-12-22.

## Status

| Data | O que aconteceu |
|---|---|
| 2026-12-22 | Teste 1 com uma lanterna IR barata: o passthrough mostra a luz IR como um **borrão roxo que acompanha o facho**. Então as câmeras coloridas do Quest 3 captam IR, só que fraco (o filtro corta-IR deixa vazar um pouco). |
| 2026-12-22 | Pesquisa feita: três caminhos de APK identificados (ver [docs/pesquisa.md](docs/pesquisa.md)). |
| próximo | **Fase 0:** testar com uma lanterna IR boa a 2, 5, 10 e 20 m e ler as capacidades da câmera por adb (ver [docs/plano.md](docs/plano.md)). |

![Teste 1: lanterna IR barata vista pelo passthrough do Quest 3](docs/img/teste-1-lanterna-barata.png)

*Teste 1: o borrão roxo no centro é a luz da lanterna IR. Ele se move junto com o facho, então é a superfície sendo
iluminada, não um reflexo na lente.*

## Conclusões até agora

1. O Quest 3 **enxerga IR pelo passthrough, mas fraco**. Filtros corta-IR comuns deixam passar cerca de 1% do
   infravermelho; o valor exato do Quest ainda precisa ser medido.
2. A luz no alvo cai com o quadrado da distância. **Pra dobrar o alcance é preciso 4x mais luz** (ou 4x mais
   sensibilidade).
3. Existem três caminhos de APK, do mais simples ao mais forte:
   - **A:** passthrough do próprio sistema com filtro de cor NVG e ganho. Rápido de fazer, menor atraso.
   - **B:** o app lê as câmeras e processa a imagem (preto e branco, ganho, redução de ruído). Ganho real pequeno
     (estimativa: 2 a 4x sobre o A).
   - **C:** câmera USB externa sem filtro IR. Ordem de 100x mais sensível a IR. Já existe um projeto aberto que faz
     isso funcionar no Quest 3 (Quest3NV).
4. Ordem recomendada: **Fase 0 (testes) → A → B se precisar → C** se A e B não alcançarem a distância de jogo.

## Documentos

| Arquivo | Conteúdo |
|---|---|
| [docs/conversa.md](docs/conversa.md) | Histórico da conversa que deu origem ao projeto |
| [docs/pesquisa.md](docs/pesquisa.md) | Pesquisa e análise: o que o Quest 3 permite e onde o APK pode ganhar |
| [docs/plano.md](docs/plano.md) | Plano por fases, ferramentas a instalar e registro de testes |
| [tools/fase0-camera-dump.ps1](tools/fase0-camera-dump.ps1) | Lê as capacidades das câmeras do Quest por adb (Fase 0) |
