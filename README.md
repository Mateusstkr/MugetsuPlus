<div align="center">

# Mugetsu+

**Launcher independente para AdventureQuest Worlds**

Consulte a Wiki, acompanhe seus objetivos e traduza o chat sem sair do jogo.

**Windows x64**　·　**DirectX 12 / Vulkan**　·　**Código aberto**

[**Baixar Mugetsu+**](https://github.com/Mateusstkr/MugetsuPlus/releases/latest)　·　[Instalação](#instalação)　·　[Novidades](#o-que-o-mugetsu-adiciona)　·　[Privacidade](#privacidade-e-conta)　·　[Compilação](#compilação)

</div>

---

O **Mugetsu+** é uma versão independente do [Mugetsu](https://github.com/mugetsu-aqw/mugetsu). Mantém a base do Ruffle e os controles de desempenho do projeto original. O **+** reúne as ferramentas abaixo para consultar o jogo, acompanhar objetivos e conversar com outros jogadores.

> [!WARNING]
> Este projeto não é oficial. A [seção 6.2 dos termos da Artix](https://www.artix.com/policy-terms) proíbe interfaces de terceiros e modificações na experiência do jogo. O uso pode colocar a conta em risco de sanção.

## Instalação

> [!IMPORTANT]
> Use **Windows 10 ou 11 de 64 bits**, conexão com a internet e placa de vídeo compatível com **DirectX 12 ou Vulkan**. Para a Wiki, a Char Page e o calendário, instale o [Microsoft Edge WebView2 Runtime](https://developer.microsoft.com/en-us/microsoft-edge/webview2/#download) se ainda não estiver instalado. Escolha **Evergreen Bootstrapper** ou **Evergreen Standalone Installer x64**.

| Componente | O que fazer |
| :--- | :--- |
| Memória | Mínimo de 8 GB de RAM e 2 GB de memória de vídeo com qualidade baixa. Recomendado a partir de 16 GB e 4 GB, respectivamente. |
| Driver de vídeo | Se necessário, atualize pelo fabricante da sua placa — [NVIDIA](https://www.nvidia.com/en-us/drivers/), [AMD](https://www.amd.com/en/support/download/drivers.html) ou [Intel](https://www.intel.com/content/www/us/en/download-center/home.html). |
| Tradutor | Reserve cerca de 1,5 GB. O launcher instala automaticamente o Python, os modelos e os componentes do Visual C++ usados pelo tradutor. |
| Ferramentas de desenvolvimento | Git, Rust, Java e Visual Studio são usados apenas para compilar o projeto. |

1. Em [**Releases**](https://github.com/Mateusstkr/MugetsuPlus/releases/latest), baixe `Mugetsu+.zip`.
2. Extraia a pasta inteira. Mantenha a pasta `Core` ao lado de `Mugetsu+.exe`.
3. Abra **Mugetsu+.exe**. No primeiro uso, o tradutor baixa os componentes em segundo plano. Você pode jogar durante a instalação.

## O que o Mugetsu+ adiciona

### Wiki e navegação

- **Options → Wiki** abre a AQW Wiki Enhanced ao lado do jogo. Expanda ou recolha o painel para ajustar a leitura. O launcher lembra sua escolha.
- **W em uma missão** procura a página da missão pelo índice da Wiki. O índice pode ser atualizado quando você usa a integração.
- **Char Page** abre dentro do launcher. Clique em um item para consultar a Wiki ao lado, sem perder a página do personagem. A sincronização opcional ajuda a identificar itens da conta.
- **Calendário e links da web** abrem no navegador integrado. O **X** fecha a página e devolve o espaço ao jogo.

### Planejamento e combate

| Onde abrir | O que você encontra |
| :--- | :--- |
| **Quests → Objetivos** | Diárias, semanais e mensais com objetivo, acesso e situação. Clique nos cabeçalhos para ordenar ou no nome de uma missão para consultar a Wiki. |
| **Book of Lore → Ultras** | Mecânicas, estratégias, equipes, alternativas de classe e equipamentos para quem joga com ou sem Forge. |
| **Inventário** | Ícones e descrições de consumíveis em português. Passe o mouse sobre **?** para consultar efeitos de encantamentos de armas, elmos e capas. |
| **Stats Overview** | Atributos e modificadores em português, com a apresentação do jogo. |

### Conversa e ajustes

O tradutor funciona no chat padrão e no minimalista. **Clique esquerdo** liga ou desliga a tradução. **Clique direito** abre as opções de envio. Por exemplo, você pode ler em português e responder em inglês.

O menu de **clique direito no jogo** foi traduzido. Nele você encontra os controles do Mugetsu para API gráfica, FPS, memória e interpolação de quadros. O Mugetsu+ também ajusta o volume das músicas de mapas para respeitar a configuração de música sem silenciar os efeitos sonoros.

## O launcher joga por mim?

**Não.** Você controla o personagem, escolhe as habilidades e decide quando enviar mensagens. As ferramentas adicionadas não incluem bot de combate, farm automático, entrada automática em servidores ou entrega automática de missões.

- **Objetivos** consulta dados do personagem já disponíveis no jogo. O [painel](https://github.com/Mateusstkr/MugetsuPlus/blob/main/source/Core/Dailies/DailyPanel.as) não injeta pacotes para aceitar ou concluir missões.
- **Ultras, atributos e encantamentos** apresentam informações para orientar suas escolhas. As ações em combate ficam com você.
- **Tradutor** processa o texto localmente. Quando você envia uma mensagem, ela segue pelo chat do jogo.
- **Wiki** usa requisições web para consultar páginas e sincronizar o inventário com a Artix. O jogo também precisa de comunicação com os servidores para funcionar.

A ausência de automação de combate não garante aprovação pela Artix. Consulte a [seção 6.2 dos termos de uso](https://www.artix.com/policy-terms) antes de decidir usar o launcher.

## Privacidade e conta

**O Mugetsu+ não exige uma conta própria.** Nas integrações revisadas, não identificamos envio de senhas, cookies, inventário ou mensagens aos mantenedores do Mugetsu+ ou do Mugetsu original. A telemetria opcional da Wiki Enhanced está desativada nesta distribuição. Isso impede o envio de estatísticas de uso. A sincronização de itens continua habilitada e usa a sessão da Artix.

| Recurso | No seu computador | Quando usa a internet |
| :--- | :--- | :--- |
| Jogo | Preferências e dados locais do Ruffle | Login, personagens, missões e mensagens passam pelos serviços do AQW. |
| Wiki Enhanced | Cookies, sessão e dados sincronizados no perfil do WebView2 | A consulta de inventário usa a sessão da Artix em `account.aq.com`. A Wiki e os sites abertos recebem as requisições normais de navegação. |
| Índice de missões | Cópia local para consultas | O índice público do AQWikiTools vem do GitHub. |
| Tradutor | Modelos e processamento das mensagens | A instalação baixa os componentes. A tradução não envia o chat a uma API de tradução. Ao enviar uma mensagem, o texto de saída vai para o jogo. |

> [!TIP]
> Para sincronizar o inventário, confira se o endereço é **https://account.aq.com** antes de entrar. Nunca entregue senhas, códigos ou arquivos de sessão a quem oferece suporte. Em um computador compartilhado, saia da conta antes de fechar o painel. Fechar a janela preserva a sessão local.

Guardar dados no computador não elimina todos os riscos. Baixe apenas de uma origem confiável e confira o código se quiser verificar o funcionamento.

<details>
<summary><strong>Downloads, espaço em disco e dados locais</strong></summary>

As mensagens recebidas são traduzidas para português do Brasil. Para enviar, escolha o texto original ou um dos idiomas disponíveis — português, inglês, espanhol, francês, italiano e alemão.

Reserve cerca de 1,5 GB livres para os componentes e modelos em `%LOCALAPPDATA%\Ruffle\Translator`. Se fechar o launcher durante a instalação, abra-o novamente para concluir o download. Os pacotes já instalados são reaproveitados.

A tradução ocorre no computador. O texto do chat não é enviado a um serviço externo de tradução. O jogo continua usando a conexão normal com os servidores do AQW. O processo de tradução encerra após um período de inatividade.

O navegador integrado guarda cookies e dados da sessão em `%LOCALAPPDATA%\Ruffle\Wiki`. Mantenha essa pasta privada.

</details>

## Compilação

[Consultar o código da Wiki](https://github.com/Mateusstkr/MugetsuPlus/tree/main/source/Core/Wiki) · [Consultar o tradutor](https://github.com/Mateusstkr/MugetsuPlus/tree/main/source/Core/Translator) · [Histórico de alterações](https://github.com/Mateusstkr/MugetsuPlus/blob/main/CHANGELOG.md)

Use o PowerShell 7 no ambiente de desenvolvimento x64 do Visual Studio, com as ferramentas de C++, Windows SDK, Git, Java 17 ou superior e Rust MSVC na versão indicada em `source/RUST_VERSION`.

```powershell
$version = (Get-Content .\source\RUST_VERSION -Raw).Trim()
$env:RUSTUP_TOOLCHAIN = "$version-x86_64-pc-windows-msvc"
rustup toolchain install $env:RUSTUP_TOOLCHAIN --profile minimal
.\source\build-windows.ps1
```

O script baixa a revisão do Ruffle fixada em `source/RUFFLE_COMMIT`, aplica os patches e monta a distribuição em `source/build/out`. Use `-PrepareOnly` para preparar os fontes ou `-NoPgo` para compilar sem o perfil de otimização. A pasta `source/build` contém arquivos gerados.

## Créditos e licença

**Mugetsu+** desenvolvido por [Mateusstkr](https://github.com/Mateusstkr) com assistência do **OpenAI Codex** na programação, nos testes e na documentação.

Projeto independente, sem vínculo oficial com a Artix Entertainment. Consulte os [termos da Artix](https://www.artix.com/policy-terms) antes de usar um cliente modificado.

Baseado em [Mugetsu](https://github.com/mugetsu-aqw/mugetsu/tree/v3.0.0/source) e [Ruffle](https://github.com/ruffle-rs/ruffle). Inclui integrações com [AQW Wiki Enhanced](https://github.com/60GHz/aqw-wiki-enhanced/tree/v0.1.0) e [AQWikiTools](https://github.com/R41CY/AQWikiTools). A tradução usa modelos do Argos Translate com CTranslate2 e SentencePiece.

Consulte a [GPL v3](LICENSE), as [licenças dos componentes](LICENSES/) e os [avisos de terceiros](THIRD-PARTY-NOTICES.txt). A reprodução de certos vídeos pode exigir o download do [OpenH264 da Cisco](https://www.openh264.org/BINARY_LICENSE.txt).
