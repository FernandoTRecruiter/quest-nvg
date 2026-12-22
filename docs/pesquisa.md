# Pesquisa: tirar o máximo do Quest 3 como visão noturna

Data: 2026-12-22. Headset: Meta Quest 3 (não o 3S).

Os números marcados como **estimativa** são contas minhas, não medições. Os marcados como **testar** ainda não têm
resposta confiável e entram na Fase 0 do [plano](plano.md).

## Resumo

- O passthrough do Quest 3 capta IR, mas fraco: o filtro corta-IR das câmeras coloridas deixa vazar pouco. O teste 1
  confirmou isso (borrão roxo que acompanha o facho).
- Filtros corta-IR comuns deixam passar cerca de **1% em média** entre 750 e 1100 nm (exemplo de datasheet da FLIR:
  média 1%, máximo 3%). Se o do Quest for parecido, uma lanterna IR rende para a câmera como uma luz visível uns
  **100x mais fraca**. O valor real do Quest: **testar**.
- O alcance cresce com a raiz quadrada da luz: **4x mais luz ou sensibilidade = 2x a distância**.
- Três caminhos de APK:

| | Caminho | O que ganha | Esforço |
|---|---|---|---|
| **A** | Passthrough do sistema com filtro de cor (gradiente NVG + ganho) | Imagem mais clara e verde, menor atraso possível. Não capta mais luz. | Baixo |
| **B** | App lê as câmeras (Passthrough Camera API) e processa no GPU | Redução de ruído e talvez exposição maior. **Estimativa: 2 a 4x** sobre o A. | Médio/alto |
| **C** | Câmera USB externa sem filtro IR (projeto aberto Quest3NV) | **Ordem de 100x** mais sensível a IR. É o "NVG de verdade". | Médio (já existe base pronta) |

- Recomendação: **Fase 0 (testes) → A → B se precisar → C** se A e B não alcançarem a distância de jogo.

---

## 1. O que o Quest 3 tem

| Peça | Detalhe | Acesso pelo app? |
|---|---|---|
| 2 câmeras coloridas (frente) | Fazem o passthrough. Têm filtro corta-IR, mas ele vaza um pouco (teste 1). | Sim, pela Passthrough Camera API |
| 4 câmeras monocromáticas | Rastreamento. Veem IR muito bem. | **Não.** Nenhuma API libera; pedido aberto no fórum da Meta |
| Iluminadores IR | **Não tem** (o Quest 3S tem 2) | — |
| Rastreamento | Precisa de luz visível ou IR. No escuro total, o Quest 3 perde o rastreamento da cabeça. | — |

- A Meta recomenda **pelo menos 50 lux** para o passthrough colorido. Lua cheia: ~0,1 a 0,3 lux.
- Atraso do passthrough do sistema: **~35 a 40 ms** (OptoFidelity, 2024). Outro estudo, com outro método, mediu
  ~50 ms.

## 2. A física: o alcance é o problema

- **Filtro:** o IR que chega no sensor passa por um filtro que corta quase tudo. A lanterna tem que compensar isso.
- **Distância:** a luz no alvo cai com o quadrado da distância.

| Distância do alvo | Luz no alvo, comparada a 50 cm |
|---|---|
| 5 m | 100x menos |
| 10 m | 400x menos |
| 20 m | 1.600x menos |

- **Alcance ∝ √luz:** para dobrar a distância útil, 4x mais potência na lanterna, ou 4x mais sensibilidade no
  app/câmera. Isso vale para os três caminhos e é a régua para comparar as opções.
- **850 nm vs 940 nm:** o silício é bem mais sensível em 850 nm, e o vazamento do filtro é parecido nas duas. Para
  as câmeras do Quest, **850 nm é melhor**. Desvantagem: o LED de 850 nm tem um brilho vermelho fraco visível de frente.
- **Lanterna com zoom** (as de caça noturna) concentra o facho e ganha alcance no centro. Uma lanterna com facho aberto
  ajuda de perto e também alimenta o rastreamento.

## 3. Caminho A: passthrough do sistema + filtro de cor

O app não lê a câmera. Ele só pede ao sistema para mudar as cores do passthrough que o próprio Quest já desenha.

**Como (Unity, Meta XR SDK):** métodos do `OVRPassthroughLayer`:
- `SetColorMap` / `SetColorMapMonochromatic`: mapa de **luminância → cor** (256 níveis). Dá para fazer um gradiente
  que leva os tons escuros (ex.: 0 a 40) até verde forte. É ganho + gama + cor de NVG numa coisa só. No OpenXR é o
  `XrPassthroughColorMapMonoToRgbaFB`.
- `SetBrightnessContrastSaturation`: brilho de -100 a 100, contraste e saturação (no espaço CIELAB).
- `SetColorLut(lut, peso)`: tabela de cor 3D, até 64 por eixo. Leve o bastante para mudar a cada quadro.
- Esses modos são **exclusivos**: chamar um substitui o outro.

**Vantagens:**
- Menor atraso possível (é o passthrough do sistema, ~35 a 40 ms).
- Campo de visão inteiro, **estéreo com profundidade correta**, reprojeção do sistema.
- Não precisa de permissão de câmera.
- Dá para controlar ganho e gama no analógico em tempo real.

**Limites:**
- Trabalha na imagem já processada, com 8 bits. Esticar os tons escuros cria faixas (banding) e mostra o granulado.
- Não controla a exposição da câmera e não faz redução de ruído entre quadros.
- **Testar:** o passthrough do sistema continua funcionando quando o rastreamento se perde no escuro?

**Veredito:** é o protótipo mais rápido (1 ou 2 sessões) e já responde se a lanterna boa basta para CQB.

## 4. Caminho B: o app processa a imagem das câmeras

O app recebe os quadros das câmeras coloridas pela **Passthrough Camera API** (Android Camera2) e desenha a própria
imagem.

**O que a API oferece (docs da Meta):**
- Câmeras: **só as 2 coloridas** (tag `com.meta.extra_metadata.camera_source` = 0; `position` 0 = esquerda,
  1 = direita).
- Resoluções: 1280x960, 1280x1280 (v83+), **1728x1728 no Quest 3/3S com Horizon OS v209+**. Escolher pela lista
  suportada, não fixar no código.
- **60 Hz**, formato YUV420, **20 a 40 ms** de atraso de captura, ~1 a 2% de GPU por câmera.
- Permissões: `android.permission.CAMERA` + `horizonos.permission.HEADSET_CAMERA`; o passthrough precisa estar ligado.
  Camera2 a partir do Horizon OS v76 (outra fonte diz v74).
- Desde a v209, os quadros trazem **tempo de exposição e sensibilidade (ISO)** como metadados.
- Pose da lente (`LENS_POSE_*`) e horário de cada quadro permitem reprojetar a imagem com o movimento da cabeça
  (um projeto público fez isso: o PR #1000 do tommy-xr/functor).

**Onde o app pode ganhar (pipeline no GPU):**
1. **Preto e branco somando R+G+B.** O IR que vaza cai nos três canais; somar aproveita todo o sinal.
2. **Subtrair o nível de preto + ganho + curva gama/log** para abrir as sombras.
3. **Redução de ruído temporal:** média de 2 a 4 quadros, compensando a rotação da cabeça com a pose de cada quadro.
   4 quadros ≈ 2x menos ruído. Cria rastro em movimento rápido, então deve ser ajustável.
4. **Redução de ruído espacial** (filtro bilateral ou agrupar 2x2 pixels) e contraste local (CLAHE).
5. **Exposição:** se a câmera aceitar controle manual, ou faixa de FPS mais baixa (ex.: 30 em vez de 60), cada quadro
   pega o dobro de luz (com mais borrão de movimento). **Testar.**
6. **Exibição:** quadro reprojetado no mundo quando o rastreamento está bom; preso à cabeça quando ele se perde.
   Paleta verde ou branca.

**Dúvidas (testar na Fase 0):**
- A câmera aceita controle manual de exposição/ISO (`MANUAL_SENSOR`)? Quais faixas de FPS ela oferece? O
  `adb shell dumpsys media.camera` deve mostrar isso sem precisar de app.
- Dá para abrir as **duas câmeras ao mesmo tempo** (estéreo)? As fontes se contradizem. Se não der, a imagem fica sem
  profundidade.

**Estimativa de ganho:** redução de ruído (≈2x) + exposição maior se permitida (≈2x) = **2 a 4x** sobre o caminho A.
Em alcance, isso vale **1,4 a 2x mais distância**. Ajuda, mas não muda de patamar.

**Atraso estimado:** 20 a 40 ms de captura + processamento + tela ≈ **40 a 70 ms** (**estimativa**). É um pouco pior
que o passthrough do sistema.

## 5. Caminho C: câmera USB externa sem filtro IR

O Quest vira só a tela, o processador e o suporte. A imagem vem de uma câmera de visão noturna ligada na porta USB-C.

**Já existe um projeto aberto que faz isso no Quest 3:**
[Quest3NV](https://github.com/KaiSuomi-hub/Quest3NV) (v0.4.0, 2026-12-10).
- Câmera de referência: **Sony IMX585 (STARVIS 2) monocromática, USB 3**, com o filtro corta-IR de 650 nm removido.
  Vê de 700 a 950 nm. Lente C-mount **16 mm f/1,4** (≈38° x 22°) ou a lente original de 102°.
- App próprio com libusb + libuvc compilados pelo NDK. Funciona: **720p60 sem compressão** ou **1080p30 MJPEG**.
- Resolveram um limite do USB do Quest 3: o controlador não aguenta os pacotes isócronos maiores (alt 11). O libuvc
  modificado escolhe a menor configuração que serve (até 24.576 bytes por intervalo).
- Imagem **presa à cabeça**, em escala 1:1, e **continua funcionando quando o rastreamento se perde**. Passthrough em
  volta com opacidade ajustável.
- Exposição/ganho manual, ganho automático com limites, ganho digital, gama, filtro de ruído 2x2, HUD vermelho fraco,
  controles travados quando o HUD está escondido.
- Atraso estimado por eles: **30 a 60 ms** (ainda não medido).
- Suporte impresso em 3D (arquivos STEP). Próximo passo deles: câmera térmica InfiRay P2 Pro.
- Licença: **PolyForm Noncommercial** (código) e CC BY-NC-SA (suporte). Uso pessoal liberado; venda não.
- Feito em Unity 6 + Meta XR Core SDK.

**Por que é tão mais forte:** sem filtro corta-IR (~1% → ~100% do IR), sensor monocromático (sem a perda do filtro de
cor) e lente clara. **Estimativa: ordem de 100x** mais sensível a IR que as câmeras internas. É o mesmo princípio dos
NVGs digitais comerciais.

**Custos e limites:**
- Uma câmera só: sem profundidade. O campo de visão depende da lente (lente mais aberta = imagem mais escura).
- Peso extra na frente e suporte impresso.
- A porta USB-C fica ocupada: sem carregar durante o uso, a não ser com hub USB-C com PD.
- Precisa de câmera, lente e cabo USB 3 certificado (cabo USB 2 derruba para 720p10).

**Veredito:** se a Fase 0 mostrar que as câmeras internas não alcançam a distância de jogo, este é o caminho.
Começaria testando o APK deles antes de escrever código.

## 6. Comparação

| | A: passthrough + filtro | B: câmera interna processada | C: câmera USB externa |
|---|---|---|---|
| Sensibilidade a IR | base (~1% via filtro) | base x 2 a 4 (**estimativa**) | ~100x a base (**estimativa**) |
| Atraso | ~35 a 40 ms | ~40 a 70 ms (**estimativa**) | ~30 a 60 ms (**estimativa** do Quest3NV) |
| Profundidade (estéreo) | Sim | Só se abrir as 2 câmeras (**testar**) | Não (1 câmera) |
| Campo de visão | Total | Quase total (1728x1728) | Da lente (38° com 16 mm) |
| Funciona sem rastreamento | **Testar** | Sim, se a imagem for presa à cabeça | Sim |
| Custo extra | Nenhum | Nenhum | Câmera + lente + cabo + suporte |
| Esforço | Baixo | Médio/alto | Médio (base pronta) |

## 7. Problemas comuns aos três caminhos

**Limite do espaço de jogo (boundary):**
- No headset: modo desenvolvedor → **Configurações → Desenvolvedor → desligar o limite (Guardian/Boundary)**. Mantém o
  6DoF. O nome do menu pode ter mudado (o guia é de 2020).
- No APK: `<uses-feature android:name="com.oculus.feature.BOUNDARYLESS_APP" android:required="true"/>`. Só vale para
  app 6DoF. Há relatos de que o aviso "você se afastou demais" ainda aparece às vezes.
- Por adb (ferramenta de testes da Meta; precisa do PIN da loja; persiste após reiniciar):

```
adb shell content call --uri content://com.oculus.rc --method SET_PROPERTY --extra 'disable_guardian:b:true' --extra 'disable_dialogs:b:true' --extra 'disable_autosleep:b:true' --extra 'PIN:s:<PIN>'
```

  `disable_dialogs` some com diálogos do sistema; `disable_autosleep` desliga o descanso automático. Para voltar,
  repetir com `:b:false`. A Meta avisa que deixar ligado fora de testes pode desgastar a tela e a bateria.

**Menus aparecendo sem querer:**
- Desligar o **rastreamento de mãos** (o gesto de pinça com a palma para cima abre o menu).
- **Travar os controles** no app (o Quest3NV trava tudo quando o HUD está escondido).
- Ligar o **Não perturbe**. O botão Meta do controle não dá para bloquear.

**Rastreamento no escuro:**
- A lanterna IR presa no headset também ilumina as câmeras de rastreamento.
- Mostrar a imagem **presa à cabeça** quando o rastreamento cair, para não travar a visão.

**Bateria:** o Quest 3 dura ~2 h; processamento e câmera externa gastam mais. Bateria na alça traseira ajuda.

## 8. Lanterna IR

- **850 nm**, com zoom. Uma de facho fechado para longe e, se der, uma de facho aberto para perto e para o
  rastreamento.
- Montar **longe das câmeras** (em cima ou do lado), com uma aba ou tubo. Senão a luz entra no acrílico e vira clarão.
- Bateria própria da lanterna.
- **Segurança:** IR forte de perto pode machucar o olho sem a pessoa perceber (não dá reflexo de piscar). Não apontar
  no rosto de ninguém de perto.
- **Tática:** quem tem NVG no outro time vê o iluminador como um farol.

## 9. Tela e conforto

- Paleta **verde** (o olho é mais sensível ao verde, dá para deixar a tela mais escura) ou **branca**.
- Brilho da tela baixo: a tela LCD do Quest não tem preto real e ilumina o rosto no escuro.
- HUD em **vermelho fraco**.
- Gravar a visão noturna (para vídeo) é possível no caminho B/C, que desenham a imagem no app.

## 10. O que ainda não sabemos (Fase 0)

1. Quanto a **lanterna boa** mostra a 2, 5, 10 e 20 m (prints).
2. Se a câmera aceita **controle manual de exposição/ISO** e quais **faixas de FPS** ela oferece
   (`adb shell dumpsys media.camera`).
3. Se as **duas câmeras** abrem ao mesmo tempo.
4. Se o **passthrough do sistema** continua quando o rastreamento cai.
5. Qual **distância** o jogo precisa (CQB ~5 a 15 m; campo aberto 20 m ou mais, como referência).

## Fontes

- [Meta: Passthrough Camera API (Android/nativo)](https://developers.meta.com/horizon/documentation/native/android/pca-native-overview)
- [Meta: Camera2 nativo](https://developers.meta.com/horizon/documentation/native/android/pca-native-documentation/)
- [Meta: Passthrough Camera API (Unity)](https://developers.meta.com/horizon/documentation/unity/unity-pca-overview/)
- [Meta: mapeamento de cores do passthrough (Unity)](https://developers.meta.com/horizon/documentation/unity/unity-customize-passthrough-color-mapping/)
- [Khronos: XrPassthroughColorMapMonoToRgbaFB](https://registry.khronos.org/OpenXR/specs/1.1/man/html/XrPassthroughColorMapMonoToRgbaFB.html)
- [Khronos: XrPassthroughBrightnessContrastSaturationFB](https://registry.khronos.org/OpenXR/specs/1.1/man/html/XrPassthroughBrightnessContrastSaturationFB.html)
- [Meta: apps sem limite (boundaryless)](https://developers.meta.com/horizon/documentation/unreal/unreal-boundaryless/)
- [Meta: scriptable testing (comandos adb)](https://developers.meta.com/horizon/documentation/native/android/ts-scriptable-testing/)
- [UploadVR: desligar o Guardian (2020)](https://uploadvr.com/how-to-disable-quest-guardian/)
- [UploadVR: Quest 3S vs Quest 3 no escuro](https://uploadvr.com/quest3s-hand-tracking-better-than-quest-3)
- [Meta: como funciona o rastreamento](https://www.meta.com/help/quest/598701621088668/)
- [Mixed News: latência do passthrough (OptoFidelity)](https://mixed-news.com/en/quest-3-vision-pro-passthrough-latency-measurement/)
- [FLIR: especificação de filtro corta-IR](https://softwareservices.flir.com/BFS-PGE-122S6/latest/40-Installation/InfraredFilters.htm)
- [Quest3NV (câmera USB de visão noturna no Quest 3)](https://github.com/KaiSuomi-hub/Quest3NV)
- [tommy-xr/functor PR #1000 (Camera2 no Quest 3, pose e horário dos quadros)](https://github.com/tommy-xr/functor/pull/1000)
- [Fórum Meta: IR night vision no Quest 3](https://communityforums.atmeta.com/discussions/OtherTroubleshooting/ir-night-vision-mode-in-quest-3/1332645)
- [Fórum Meta: pedido de acesso às câmeras IR](https://communityforums.atmeta.com/discussions/dev-quest/please-allow-ir-camera-access-via-api/1329212)
- [Fórum Meta: Quest 3S no escuro](https://communityforums.atmeta.com/discussions/OtherTroubleshooting/why-cant-i-use-my-quest-3s-in-the-dark/1336056)
