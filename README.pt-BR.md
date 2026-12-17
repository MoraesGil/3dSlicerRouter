<div align="center">

<img src="Resources/AppIcon.png" width="112" alt="Ícone do 3dSlicerRouter: modelo em camadas sobre uma mesa com uma seta de roteamento">

# 3dSlicerRouter

### O slicer certo. Sua mesa, à primeira vista.

**Automatize a abertura no slicer correto.**<br>
**Veja a mesa antes mesmo de abrir o arquivo.**

Um app nativo do macOS para abrir `.3mf` e `.gcode` no slicer certo, com ícones no Finder,
thumbnails e previews no Quick Look. Tudo funciona localmente, sem conta nem serviço de rede.

<table>
<tr><td align="center">
<h2><a href="https://github.com/MoraesGil/3dSlicerRouter/releases/latest/download/3dSlicerRouter.dmg">↓ Baixar para macOS (.dmg)</a></h2>
<p><strong>Apple silicon + Intel · macOS 14+</strong><br>
Abra o DMG e arraste para Applications.<br>
Sem Xcode, Homebrew ou Terminal.</p>
<p><a href="https://github.com/MoraesGil/3dSlicerRouter/releases">Todas as versões</a> · <a href="docs/INSTALL.pt-BR.md">Guia de instalação</a></p>
</td></tr>
</table>

[![CI](https://github.com/MoraesGil/3dSlicerRouter/actions/workflows/ci.yml/badge.svg)](https://github.com/MoraesGil/3dSlicerRouter/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-black?logo=apple)
![Swift](https://img.shields.io/badge/Swift-native-F05138?logo=swift&logoColor=white)
![Dependências](https://img.shields.io/badge/depend%C3%AAncias-0-brightgreen)
[![Licença: MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-blue)](LICENSE)

[Instalar](docs/INSTALL.pt-BR.md) · [Demo do router](#automatize-a-abertura-no-slicer-correto) · [Demo dos previews](#veja-a-mesa-antes-mesmo-de-abrir-o-arquivo) · [English](README.md)

</div>

## Automatize a abertura no slicer correto

Mantenha o 3dSlicerRouter como app padrão de `.3mf` e `.gcode`. Dê dois cliques em um arquivo:
ele lê a impressora salva e abre o **Bambu Studio**, o **OrcaSlicer**, o **Snapmaker Orca** ou o slicer escolhido.
No G-code, ele também identifica o slicer que gerou o arquivo. A escolha manual por arquivo e o
mapeamento explícito da impressora têm prioridade sobre esse gerador. Sem uma regra aplicável,
ele pergunta qual slicer instalado usar.

<img src="docs/images/routing.svg" width="100%" alt="Demo do router: um projeto Bambu Lab A1 abre no Bambu Studio e um projeto Snapmaker U1 abre no OrcaSlicer">

## Veja a mesa antes mesmo de abrir o arquivo

<img src="docs/images/router-file-icons.png" width="100%" alt="Logo inteira do Router e borda na cor de cada slicer de destino">

Os ícones de arquivo no **Finder** usam a logo inteira do Router na cor do slicer de destino.
A borda usa a mesma cor. Arquivos `.3mf` e `.gcode` com o mesmo destino usam a mesma cor.
O macOS também usa esse ícone personalizado na visualização por ícones do Finder. As thumbnails
do modelo continuam disponíveis para clientes do Quick Look. Selecione um arquivo e pressione **Espaço** para abrir o **Quick Look**: ele mostra uma imagem estática
da primeira mesa, a mesma da thumbnail. Não é preciso abrir o slicer.

| Uma mesa, cores pintadas | Várias mesas, uma visão geral (até a 1.5.x; a 1.6 mostra a primeira mesa) |
|---|---|
| <img src="docs/images/preview-snapmaker-u1-painted-faces.png" width="440" alt="Preview gerado de uma mesa Snapmaker U1 com um cubo pintado em quatro cores de filamento"> | <img src="docs/images/preview-bambu-h2d-four-plates.png" width="440" alt="Visão geral gerada para o Quick Look com as quatro mesas de um projeto Bambu Lab H2D"> |

*Previews gerados pelo 3dSlicerRouter com os projetos sintéticos de [samples/](samples/).*

- **Geometria e cores do 3MF:** os previews usam o modelo, as cores dos filamentos e as faces pintadas salvas no projeto.
- **Previews de G-code:** mostram a thumbnail embutida, quando disponível. Sem ela, o app renderiza o
  caminho de extrusão na cor do filamento de cada ferramenta.
- **Render local:** SceneKit e Metal geram os previews no Mac. Não é preciso modelo de IA, API key ou conta.

O Finder espera 120 segundos a partir da criação ou do último salvamento, o que for mais recente,
antes de gerar prévias e miniaturas. Você pode abrir o arquivo no fatiador imediatamente.

A thumbnail e a prévia do Espaço usam uma única imagem por revisão do arquivo. Ela só é renderizada quando
o Finder pede um arquivo salvo e fica em cache por caminho, tamanho e data de modificação. Se o render
falhar ou o projeto comprimido exceder 250 MB, usa a imagem salva pelo slicer, que pode estar
desatualizada. Veja [Previews sob demanda](#previews-sob-demanda).

## O problema

Bambu Studio, Snapmaker Orca, OrcaSlicer e PrusaSlicer salvam `.3mf`, e o Finder só aceita um app
padrão para essa extensão. Com impressoras de duas marcas, você acaba abrindo um projeto do U1 no
Bambu Studio (ou um da A1 no Orca) e ganha aviso de preset, filamento faltando ou tipo de mesa trocado
sem perceber.

O 3dSlicerRouter vira o app padrão de `.3mf` e `.gcode`. Ele lê o `printer_model` e entrega o arquivo
ao slicer configurado. No G-code, também usa o gerador identificado, depois das escolhas manuais
e dos mapeamentos explícitos. Sem uma regra aplicável, pergunta qual slicer instalado usar.

## Qualquer impressora, qualquer fatiador

| | Impressora no arquivo | Abre no |
|:-:|---|---|
| <img src="docs/images/app-bambu-studio.png" width="40" alt="Bambu Studio"> | `Bambu Lab A1`, `A1 mini`, `P1S`, `X1C`, `H2D`, … | **Bambu Studio** |
| | `Snapmaker U1`, `J1`, `Artisan`, … | **OrcaSlicer oficial** |
| | `Prusa`, `Original Prusa`, … | **OrcaSlicer oficial** |
| | Qualquer outra (`Elegoo Centauri Carbon`, …) | **OrcaSlicer oficial** |
| | Sem impressora declarada | **Pergunta entre os fatiadores instalados** |

O OrcaSlicer oficial é o padrão para projetos novos de impressoras que não são Bambu. Segure Option
ao abrir para escolher entre os fatiadores instalados ou **Outro app…**, um seletor nativo
para os fatiadores em `/Applications`. Marque *Usar sempre para esta impressora* para definir
uma regra para aquele modelo. Também dá para mapear pelo terminal:

```sh
3dSlicerRouter --map "Original Prusa MK4S" /Applications/PrusaSlicer.app
3dSlicerRouter --mappings
```

Precisa do outro fatiador para um arquivo? **Segure ⌥ (Option) ao abrir** e escolha. O *Abrir com*
do Finder continua funcionando, e o próximo duplo clique lê o arquivo de novo.

## Já está aberto? Nada de segunda janela

O Bambu Studio, o OrcaSlicer e o Snapmaker Orca abrem **outra instância** quando você abre um projeto que já está
aberto, e você acaba editando o mesmo arquivo em duas janelas. O 3dSlicerRouter confere antes. Se o
arquivo é o projeto aberto de um fatiador em execução, ele avisa, diz se há alterações não salvas e
oferece:

- **Ir para o fatiador**: ativa a instância do fatiador em execução.
- **Reiniciar e recarregar**: fecha a instância do fatiador, que pode conter outras janelas. O fatiador
  pode perguntar sobre alterações não salvas antes de reabrir o arquivo do disco.
- **Abrir outra cópia**: o comportamento antigo, se você quiser mesmo.

Ele lê as pastas de recuperação que os fatiadores mantêm em `$TMPDIR` enquanto o projeto está
aberto, então não precisa de permissão extra. `3dSlicerRouter --inspect arq.3mf` mostra o mesmo.

## Previews sob demanda

Não há processo em background, varredura de disco nem catálogo. Nada roda enquanto você não está olhando um arquivo.

- O Finder pede às extensões do Quick Look uma thumbnail ou prévia quando mostra um arquivo salvo.
  A extensão renderiza uma vez a geometria atual da primeira mesa para aquela revisão e guarda a imagem em
  `~/Library/Application Support/3dSlicerRouter/previews`.
- O render pesado espera enquanto o Mac está ocupado (CPU ou GPU em 30% ou mais, menos de 25% de memória
  disponível, modo de pouca energia ou Mac quente). Nesse caso o Finder mostra a miniatura embutida do fatiador, se o
  arquivo tiver uma, e pode mantê-la até o arquivo mudar. Um arquivo sem miniatura embutida fica com o ícone padrão
  até um pedido posterior. Nada tenta de novo em segundo plano.
- A chave do cache é caminho + tamanho + data de modificação, então salvar invalida a imagem. O cache guarda
  no máximo 300 imagens e 120 MB; as mais antigas saem primeiro.
- Um render pesado por vez, compartilhado pelas duas extensões do Quick Look. Entre os pedidos, o macOS suspende a extensão: ela não usa
  CPU e mantém só alguns megabytes, que o sistema recupera quando precisa de memória. A extensão não se
  encerra sozinha, porque um temporizador de saída disparava quando o pedido seguinte acordava o processo e derrubava esse pedido.
- A prévia do Espaço mostra a mesma imagem da thumbnail (primeira mesa, estática).

## Como decide

A tabela abaixo descreve o roteamento de 3MF. No G-code: escolha confirmada por arquivo → mapeamento explícito → gerador declarado → padrão da impressora ou seletor. Um arquivo copiado de outro Mac não autoriza um novo caminho de aplicativo.

| Situação | Resultado |
|---|---|
| Primeira abertura de 3MF | Regra explícita da impressora; sem regra, Bambu Studio para Bambu Lab e OrcaSlicer oficial para as demais |
| Mesmo arquivo, mesma impressora | Onde abriu da última vez, inclusive escolha manual |
| Impressora mudou dentro da marca (A1 → A1 mini) | Mesmo fatiador, sem perguntar |
| Impressora mudou para Bambu Lab (U1 → A1) | Bambu Studio, sem perguntar |
| Impressora mudou para outra marca (A1 → U1) | Pergunta, com o fatiador mapeado em primeiro |
| G-code com gerador identificado | Escolha manual por arquivo e mapeamento explícito têm prioridade; sem eles, usa o gerador |
| Arquivo sem impressora e sem gerador reconhecido | Escolha manual salva; sem escolha manual, pergunta entre os fatiadores instalados |
| Fatiador definido foi desinstalado | Pergunta entre os fatiadores ainda instalados |
| ⌥ segurado ao abrir | Sempre pergunta |
| Arquivo já aberto num fatiador | Ir para ele, reiniciar e recarregar ou abrir outra cópia |

A decisão fica num índice SQLite local e no arquivo, como atributo estendido
(`com.moraesdev.slicer-router`). Os fatiadores substituem o arquivo ao salvar, o que apaga o atributo;
o router então acha a decisão pelo caminho e grava de novo. **O router nunca altera o conteúdo do
arquivo.**

Cada escolha registra bundle ID, caminho e nome do aplicativo. O OrcaSlicer oficial
(`com.orcaslicer.OrcaSlicer`, `/Applications/OrcaSlicer.app`) e o Snapmaker Orca
(`com.snapmaker.snapmaker-orca`, `/Applications/Snapmaker Orca.app`) são escolhas separadas.
As escolhas salvas por arquivo e as regras explícitas por impressora têm prioridade sobre o novo padrão.
O caminho registrado tem prioridade enquanto o aplicativo nele tiver o bundle ID correspondente.
Abrir o arquivo diretamente em outro slicer não atualiza a escolha do router.

> Por que não o campo `Application`? O Snapmaker Orca também grava `BambuStudio-…` nele. A impressora
> vem de `Metadata/project_settings.config` → `printer_model`.

## Instalar

1. **[Baixe 3dSlicerRouter.dmg](https://github.com/MoraesGil/3dSlicerRouter/releases/latest/download/3dSlicerRouter.dmg)**. O mesmo app atende Apple silicon e Intel, no macOS 14 ou mais novo.
2. Abra o DMG e arraste **3dSlicerRouter** para **Applications**. Ejete a imagem de disco.
3. Abra o app em **Aplicativos** e escolha **Usar para .3mf e .gcode**. Mantenha um fatiador instalado.

Você não precisa de Xcode, Homebrew nem Terminal. A Release inclui um ZIP alternativo e hashes SHA-256.

**Autorização na primeira abertura:** o app usa assinatura ad-hoc, sem Developer ID nem notarização.
O macOS pode bloquear a abertura. Se você confia no download, siga as [instruções da Apple para Abrir Mesmo Assim](https://support.apple.com/102445).
Macs gerenciados podem impedir essa autorização. Não desative o Gatekeeper nem remova a quarentena.

<details>
<summary>Compilar a partir do código (desenvolvedores)</summary>

Precisa de macOS 14 ou mais novo e de pelo menos um fatiador.

```sh
brew install xcodegen
git clone https://github.com/MoraesGil/3dSlicerRouter.git && cd 3dSlicerRouter
./scripts/build.sh --install
alias 3dSlicerRouter=/Applications/3dSlicerRouter.app/Contents/MacOS/3dSlicerRouter   # coloque no ~/.zshrc
3dSlicerRouter --set-default
```

O build local usa assinatura ad-hoc. O script não fornece assinatura Developer ID nem notarização.
Dependências, atualização e **desinstalação**: [docs/INSTALL.pt-BR.md](docs/INSTALL.pt-BR.md).

Se o serviço de build do Xcode travar, `./scripts/build.sh --native --test` gera o mesmo app universal e
roda a suíte completa com `swiftc` e `xctest`. O SDK e as ferramentas de linha de comando do Xcode continuam necessários.

</details>

## Teste

Sete projetos 3MF sintéticos pequenos em [`samples/`](samples/) demonstram o roteamento e os previews:

```sh
open samples/bambu-a1-keychain-tray.3mf        # Bambu Studio
open samples/snapmaker-u1-four-colors.3mf      # OrcaSlicer
open samples/no-printer-declared.3mf          # escolher um fatiador instalado
3dSlicerRouter --inspect samples/*.3mf         # mostra cada decisão, sem abrir nada
```

## Linha de comando

`3dSlicerRouter` é o alias da [instalação](#instalar), apontando para
`/Applications/3dSlicerRouter.app/Contents/MacOS/3dSlicerRouter`.

| Comando | O que faz |
|---|---|
| `--inspect arq.3mf\|arq.gcode…` | Impressora, thumbnail, escolha salva e decisão; não abre slicer nem altera o conteúdo |
| `--map "<impressora>" /Applications/App.app` | Manda essa impressora para qualquer fatiador |
| `--mappings` | Lista os padrões por marca e os seus mapeamentos |
| `--list-slicers` | Lista somente os fatiadores instalados e seus caminhos |
| `--render arq.3mf\|arq.gcode out.png [px]` | Preview isométrico em PNG |
| `--forget arq.3mf\|arq.gcode…` | Apaga a memória do router nesses arquivos |
| `--set-default` | Torna o router o app padrão de `.3mf` e `.gcode` |

## Arquivos sem impressora

Arquivos sem impressora declarada e sem gerador de G-code reconhecido perguntam qual slicer usar.
O seletor verifica instalações em `/Applications`, `~/Applications`, suas subpastas e os registros dos três fatiadores principais
no macOS. Só entram apps com executável presente, incluindo PrusaSlicer e outros fatiadores
reconhecidos quando instalados. Apps removidos e links quebrados ficam fora da lista.

Uma escolha manual salva continua válida para aquele arquivo. Decisões automáticas antigas
que usavam OrcaSlicer por falta de impressora voltam a perguntar. As regras são executadas localmente. O 3dSlicerRouter continua como app padrão de `.3mf` e `.gcode`.

<p align="center">
<img src="docs/images/installed-slicers-after.png" width="294" alt="Seletor nativo de um 3MF sintético, com OrcaSlicer, Bambu Studio e Snapmaker Orca instalados no Mac de teste">
</p>

*Seletor nativo com sample sintético. A lista corresponde aos fatiadores instalados no Mac de teste.*

## Renderização local e privacidade

As thumbnails usam a geometria e as cores dos filamentos, renderizadas com SceneKit e Metal.
Câmera e iluminação são definidas pelo código. Nenhum modelo de IA participa. Em verificações locais,
o mesmo sample produziu PNGs com hashes iguais. Não há garantia de pixels idênticos entre versões
de macOS ou GPUs diferentes.

O app mantém escolhas e previews na pasta Application Support do usuário. Ele só lê os arquivos
que você abre ou cuja prévia o Finder pede. O aplicativo não tem cliente
de rede nem configuração de credenciais.

## Perguntas frequentes

**Ele mexe nos meus arquivos?** Ele grava metadados de roteamento e do ícone do Finder no arquivo.
O conteúdo do 3MF ou G-code continua idêntico, byte a byte.

**Como escolhe o slicer para G-code?** O Router identifica o gerador nos comentários do arquivo.
Uma escolha manual salva por arquivo ou um mapeamento explícito da impressora tem prioridade.
Segure **⌥ (Option)** ao abrir para escolher outro slicer.

**Todos os ícones mudam logo após instalar?** Não. A logo inteira do Router e sua borda usam a cor
do slicer de destino, igual para `.3mf` e `.gcode`. Os ícones são atualizados ao abrir
o arquivo e quando o Finder solicita
uma thumbnail. Arquivos nunca abertos nem pré-visualizados podem manter o ícone anterior. A visualização por
ícones do Finder também mostra a logo personalizada; pressione **Espaço** para conferir o modelo no Quick Look. Se o arquivo não permitir escrita ou o sistema de arquivos
não aceitar atributos estendidos, a abertura continua funcionando; o Finder usa o ícone da extensão
ou a thumbnail de fallback.

**O preview atualiza depois que edito o projeto?** Salvar invalida o preview gerado. Após 120 segundos
sem salvar, a próxima solicitação do Finder renderiza a geometria atual da primeira mesa. Apenas o fallback de carga/erro/projeto grande pode manter um
screenshot antigo do fatiador. Fechar sem salvar não muda nada.

**Precisa de permissão especial?** Abrir um arquivo e gerar seu preview não exige Acessibilidade,
Gravação de Tela ou Acesso Total ao Disco. Nada é registrado como item em background ou de início de sessão.

**Manda dados para algum lugar?** Não. Roteamento e previews são executados no seu Mac.
Não exigem serviço de rede, modelo de IA, API key nem conta.

**Ele roda em background?** Não. Os previews só são renderizados quando o Finder pede um arquivo salvo,
e o macOS suspende as extensões entre os pedidos.

## Roadmap

- [x] OrcaSlicer oficial como padrão, separado do Snapmaker Orca
- [ ] Padrões prontos para PrusaSlicer, Elegoo Slicer e Creality Print (hoje: *Outro app…* ou `--map`)
- [ ] Janela de configurações para os mapeamentos impressora → fatiador
- [ ] Largura de extrusão (fitas) no preview de G-code
- [ ] Release notarizado

Ideias, impressoras que roteiam errado e PRs são bem-vindos: [CONTRIBUTING.md](CONTRIBUTING.md).

## Aviso

Sem afiliação, endosso ou patrocínio da Bambu Lab ou da Snapmaker. Bambu Studio, Snapmaker Orca e
seus ícones são marcas dos respectivos donos, mostrados só para descrever compatibilidade.

## Licença

[MIT](LICENSE) © Gilberto Moraes ([@MoraesGil](https://github.com/MoraesGil))
