# Plano

Base: [pesquisa.md](pesquisa.md). Cada fase só começa se a anterior mostrar que vale a pena.

## Fase 0: testes sem programar

### 0.1 Lanterna boa (o usuário vai fazer)

- Anotar: modelo, comprimento de onda (850 ou 940 nm), potência, se tem zoom.
- Lugar bem escuro (quintal, rua sem poste, galpão).
- Alvos a **2, 5, 10 e 20 m**: parede clara, árvore e, se der, uma pessoa.
- Lanterna perto da cabeça, mas **longe das câmeras** (para não fazer clarão no acrílico).
- Em cada distância: print do passthrough com zoom fechado e com zoom aberto.
- Salvar os prints em `testes/lanterna/` e preencher a tabela no fim deste arquivo.

### 0.2 Rastreamento no escuro

- No escuro, **sem** a lanterna: o Quest perde o rastreamento? O passthrough continua aparecendo?
- Repetir **com** a lanterna IR presa no headset.

### 0.3 O que a câmera permite (adb)

1. Instalar o adb (Android Platform-Tools: `winget install Google.PlatformTools` ou o zip oficial).
2. Modo desenvolvedor ligado no Quest, cabo USB, aceitar "Permitir depuração USB" no headset.
3. Rodar: `powershell -ExecutionPolicy Bypass -File tools\fase0-camera-dump.ps1`
4. O script salva o dump completo e um resumo em `testes/camera-dump/`. Olhar no resumo:
   - `availableCapabilities`: tem `MANUAL_SENSOR`?
   - `sensitivityRange`, `exposureTimeRange`, `maxAnalogSensitivity`: faixas de ISO e exposição.
   - `aeAvailableTargetFpsRanges`: dá para baixar o FPS (exposição maior)?
   - `aeCompensationRange`, modos de redução de ruído e tonemap.

### Decisão depois da Fase 0

| Resultado | Próximo passo |
|---|---|
| Lanterna boa enxerga bem na distância que o jogo precisa | Fase 1 (caminho A) e talvez já basta |
| Enxerga, mas granulado ou curto demais | Fase 1, depois Fase 2 (caminho B) |
| Mal enxerga a 5 a 10 m | Ir direto para a Fase 3 (câmera USB externa) |

## Fase 1: APK A (passthrough + filtro NVG)

**Ferramentas a instalar** (nada disso está nesta máquina ainda): Unity Hub, Unity 6 com Android Build Support
(OpenJDK, SDK e NDK), Meta XR Core SDK pelo gerenciador de pacotes.

**Funções:**
- Passthrough em tela cheia com **gradiente NVG** (`SetColorMap`/`SetColorMapMonochromatic`): verde ou branco.
- **Ganho e gama no analógico**, em tempo real.
- Flag `BOUNDARYLESS_APP` no manifesto.
- **Travar os controles** (um botão alterna travado/destravado), HUD vermelho fraco com ganho, gama e bateria.
- Salvar as configurações.

**Pronto quando:** dá para usar no escuro do início ao fim, sem aviso de espaço de jogo e sem menu, e o alcance foi
medido de novo com a lanterna boa.

## Fase 2: APK B (câmeras processadas)

Só se a Fase 1 ficar granulada ou curta demais, e se a Fase 0 mostrar controles úteis na câmera.

**Funções:**
- Passthrough Camera API (Camera2) com a maior resolução suportada.
- Shader: soma R+G+B, nível de preto, ganho, curva gama/log.
- Redução de ruído temporal (2 a 4 quadros, compensando a rotação da cabeça) e espacial; tudo ajustável.
- Exposição manual ou faixa de FPS mais baixa, se a câmera aceitar.
- Imagem reprojetada com rastreamento; presa à cabeça sem rastreamento.
- Estéreo se as duas câmeras abrirem juntas.
- Comparar lado a lado com o caminho A (mesmo lugar, mesma lanterna).

## Fase 3: câmera USB externa (caminho C)

Se A e B não alcançarem a distância de jogo.

1. Comprar o hardware de referência do [Quest3NV](https://github.com/KaiSuomi-hub/Quest3NV): câmera IMX585
   monocromática USB 3 (sem filtro IR), lente 16 mm f/1,4 C-mount, cabo USB-C 3 certificado, suporte impresso em 3D
   (arquivos STEP do projeto).
2. Testar o **APK pronto deles** (v0.4.0) antes de escrever código.
3. Depois decidir: usar como está, adaptar (licença não comercial permite uso pessoal) ou juntar com as funções da
   Fase 1 (passthrough em volta com gradiente NVG).

## Registro de testes

| Data | Teste | Lanterna (modelo, nm, zoom) | Distância | Resultado | Print |
|---|---|---|---|---|---|
| 2026-12-22 | Lanterna barata na mesa | barata, nm ? | < 1 m | Borrão roxo fraco que acompanha o facho | [img](img/teste-1-lanterna-barata.png) |
| | | | 2 m | | |
| | | | 5 m | | |
| | | | 10 m | | |
| | | | 20 m | | |
