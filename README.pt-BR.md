# <p align="center">
  <img alt="Easy Mount EFI" src="https://i.ibb.co/S7Dyj4x4/Easy-Mount-EFI.png" width="250">
</p>
<h2 align="center">Easy Mount EFI</h2>

<p align="center">

<img src="https://img.shields.io/github/stars/Mirone/Easy-Mount-EFI?style=flat&label=Stars&color=64748b" />
<img src="https://img.shields.io/github/downloads/Mirone/Easy-Mount-EFI/total?style=flat&label=Downloads&color=64748b" />
<img src="https://img.shields.io/github/v/release/Mirone/Easy-Mount-EFI?style=flat&label=Version&color=64748b" />

</p>

[English](README.md) | **Português (Brasil)**

**Um pequeno app da barra de menus para montar, desmontar, fazer backup e ejetar partições EFI no macOS.**

O Easy Mount EFI fica na barra de menus e lista a partição EFI de cada disco físico conectado ao seu Mac. Um clique monta a partição para você editar a configuração do OpenCore ou do Clover; outro clique a desmonta. Ele foi feito pensando em quem usa Hackintosh, mas também funciona em Macs de verdade, inclusive Apple Silicon.

## Destaques

- Monte e desmonte a partição EFI de qualquer disco interno ou externo com um único interruptor.
- Veja de qual disco você iniciou e qual bootloader ele usa (OpenCore com a versão, Clover ou Apple iBoot).
- Faça o backup de toda a pasta `EFI` em um ZIP com um clique, antes de mudar qualquer coisa.
- Ejete discos externos com segurança. O disco de onde você iniciou e os discos internos nunca podem ser ejetados.
- Clique com o botão direito em um disco no Finder para montar ou desmontar a partição EFI dele.
- Helper privilegiado opcional: sem pedir a senha de administrador a cada operação.
- Sinaliza partições que acabam montadas somente para leitura e mantém a lista sincronizada quando discos são conectados, removidos ou montados fora do app.
- Atualizações automáticas, assinadas e entregues pelas Releases do GitHub.
- Disponível em inglês, português (Brasil), espanhol, russo e chinês simplificado, com seletor de idioma dentro do app.

## Requisitos

- macOS 14 Sonoma ou mais recente.
- Intel (Hackintosh ou Mac de verdade) ou Apple Silicon.
- Uma conta de administrador. Montar e ejetar exigem direitos de administrador; veja [Como o app obtém direitos de administrador](#como-o-app-obtém-direitos-de-administrador).

## Instalação

1. Baixe a versão mais recente na [página de Releases](https://github.com/Mirone/Easy-Mount-EFI/releases/latest).
2. Mova o **Easy Mount EFI** para a pasta **Aplicativos**. Isso importa se você quiser usar o helper privilegiado.
3. Abra o app. Um novo ícone aparece na barra de menus.
4. Opcional: ative a extensão do Finder (veja [Menu do Finder](#5-menu-do-finder)).
5. Opcional: escolha o idioma em **Ajustes > Preferências > Idioma** e ative o helper privilegiado em **Ajustes > Segurança**.

O app se atualiza sozinho. Você escolhe quando ele verifica em **Ajustes > Preferências > Atualizações**.

## As telas, uma a uma

### 1. Ícone na barra de menus

O Easy Mount EFI fica na barra de menus. Clique no ícone para abrir a janela principal e clique de novo, ou em qualquer outro lugar, para fechá-la. Quando há uma atualização disponível, uma pequena marca colorida aparece no ícone.

### 2. Janela principal
|<img alt="Menu Bar Extra" src="PrtSc/Main.png" width=283>|
|:----------|
| **Fig. 1**. *Main Window* |
A janela principal tem um cabeçalho, a lista de partições EFI e um rodapé com três botões (􀅴, 􀣋, 􀆨).

A lista se atualiza sozinha. Conecte ou remova um disco, ou monte uma partição pelo Terminal ou pelo Utilitário de Disco, e a lista acompanha. Imagens de disco são ignoradas. As partições aparecem com o disco de boot primeiro, depois os discos internos e por fim os externos.

**Cada partição é um cartão:**

| Elemento | O que mostra |
|---|---|
| Nome do disco | O nome do disco que contém a partição EFI. |
| **Disco de boot** e bootloader | Aparece na partição de onde você iniciou, junto com o bootloader em uso: OpenCore (com a versão), Clover ou Apple iBoot. |
| **Somente leitura** | Uma etiqueta laranja, exibida enquanto a partição está montada somente para leitura. Veja [Montagem somente leitura](#montagem-somente-leitura). |
| Segunda linha | O identificador da partição (por exemplo `disk4s1`), se o disco é interno ou externo, o sistema de arquivos e o tamanho. |
| Botão de backup  􀣔 | Visível com a partição montada. Faz o backup da pasta `EFI` em um ZIP. |
| Botão de pasta  􀈕 | Visível com a partição montada. Abre o volume no Finder. |
| Botão de ejetar 􀆥 | Visível só para discos externos de onde você não iniciou. Ejeta o disco físico inteiro. |
| Interruptor   | Monta ou desmonta a partição. Um indicador de progresso o substitui enquanto a operação roda, e o rótulo diz **Montar** ou **Desmontar**. |
| **SISTEMA** | Substitui o interruptor nas partições que não podem ser montadas, como a partição de sistema de um Mac Apple Silicon. |

**Quando não há partição EFI**, a janela mostra **Nenhuma partição EFI** e pede para você conectar um disco físico com uma partição EFI.

**Botões do rodapé**, da esquerda para a direita: **Informações do app** (o botão i), **Ajustes** (a engrenagem) e **Encerrar**.

### O que acontece ao acionar o interruptor

**Montar**

1. O app pede ao macOS direitos de administrador (ou usa o helper, se você o ativou).
2. Ele monta a partição em leitura e escrita. Se isso falhar, tenta somente leitura e mostra a etiqueta **Somente leitura**.
3. Se **Abrir o EFI montado no Finder** estiver ligado, o volume abre no Finder.
4. Se as notificações estiverem ligadas, você recebe uma mensagem quando termina.

**Desmontar**

Logo depois de uma partição ser montada, o Spotlight começa a indexá-la e pode recusar o desmonte por alguns segundos. O app espera e tenta de novo sozinho por cerca de 8 segundos, e só desiste, com uma mensagem clara, se o Spotlight ainda estiver segurando o volume. Se outro app estiver usando um arquivo da partição, o app informa isso em vez de esperar.

### Backup

O botão 􀣔 cria um ZIP da pasta `EFI` com nome como `EFI_09122026_21-14-05.zip` (dia, mês, ano e depois a hora). Se você definiu uma **pasta de backup padrão**, o arquivo vai para lá, e um nome que já existe ganha `_2`, `_3` e assim por diante, em vez de ser sobrescrito. Caso contrário, uma janela de salvar pergunta onde colocá-lo. O ZIP é montado num local temporário e só substitui o destino quando está completo, então um backup que falha nunca destrói um mais antigo. Ao terminar, o arquivo é revelado no Finder.

### Ejetar

O botão de ejetar ejeta o **disco físico inteiro** e todos os volumes dele, por isso o app pede confirmação antes (você pode desligar isso nas Preferências). Ele só é oferecido para discos externos. O disco de onde você iniciou e os discos internos não podem ser ejetados. Depois do comando, o app confere se o disco realmente saiu e avisa se ele continua conectado, por exemplo porque outro app o está usando.

### 3. Informações do app

|<img alt="Menu Bar Extra" src="PrtSc/Information.png" width=283>|
|:----------|
| **Fig. 2**. *Information Window* |

Abertas pelo botão **i**. Têm três abas.

- **Meu Mac:** um ícone de Mac animado, o nome do modelo com a versão e o build do macOS, e uma tabela com Modelo, Processador, GPU, Memória, Disco de Inicialização e Bootloader. Útil quando você pede ajuda em um fórum.
- **Atualização:** a versão instalada e a mais recente, o estado da atualização, uma lista **Novidades** com a data da versão e os botões da etapa atual (**Verificar Agora**, **Atualizar Agora**, **Lembrar Mais Tarde**, **Ver Notas de Versão**, **Reiniciar e Instalar**, **Tentar novamente**). Durante o download, mostra o progresso. As atualizações são verificadas com uma assinatura criptográfica antes de serem instaladas.
- **Doar:** um QR code do PayPal se você quiser apoiar o projeto, além do link do GitHub e do copyright.

### 4. Ajustes

Abertos pelo botão da engrenagem. Têm duas abas, **Preferências** e **Segurança**, e uma seta para voltar à janela principal.

### Preferências

|<img alt="Menu Bar Extra" src="PrtSc/Settings_01.png" width=283>|
|:----------|
| **Fig. 3**. *Preferences Window* |
| Seção | Opção | O que faz |
|---|---|---|
| Geral | **Abrir ao fazer login** | Abre o app quando você inicia a sessão. O macOS pode pedir que você aprove em Ajustes do Sistema; o app oferece um botão que abre a página certa. |
| Geral | **Mostrar notificações das operações** | Avisa quando um mount, unmount ou backup termina. Desligado por padrão. Os erros são sempre mostrados na janela. |
| Idioma | **Idioma** | Padrão do sistema, English, Português (Brasil), Español, Русский ou 简体中文. O app oferece reiniciar para aplicar a mudança. |
| Comportamento do EFI | **Abrir o EFI montado no Finder** | Abre o volume logo depois de montar. Ligado por padrão. |
| Comportamento do EFI | **Desmontar o EFI ao encerrar** | Desmonta as partições que este app montou antes de encerrar. As que você montou por outros meios ficam como estão. Desligado por padrão. |
| Comportamento do EFI | **Confirmar antes de encerrar com EFI montado** | Avisa quando partições EFI ainda estão montadas. Ligado por padrão. |
| Comportamento do EFI | **Confirmar antes de ejetar um disco** | Pergunta antes de ejetar o disco físico inteiro. Ligado por padrão. |
| Atualizações | **Verificar atualizações** | Manualmente, Ao iniciar ou A cada 24 horas (o padrão). |
| Atualizações | **Verificar ao abrir a tela de atualização** | Procura uma nova versão assim que a aba Atualização abre. Ligado por padrão. |
| Backup | **Pasta de backup padrão** | Escolha uma pasta (o app a lembra) ou limpe a escolha para ser perguntado a cada vez. |

### Segurança
|<img alt="Menu Bar Extra" src="PrtSc/Settings_02.png" width=283>|
|:----------|
| **Fig. 4**. *Security Window* |

Esta aba explica e controla como o app obtém direitos de administrador. Os detalhes estão na próxima seção.

- **Helper privilegiado:** um interruptor para ativar o helper, uma linha de estado (ativo, aguardando aprovação, não instalado) e um botão que abre os Ajustes do Sistema. Se a última tentativa de usar o helper falhou, o motivo é mostrado e o app recorre ao diálogo de senha do macOS. Se o app não estiver na pasta Aplicativos, um aviso diz para movê-lo.
- **Credencial de administrador salva:** um interruptor para lembrar a sua senha de administrador no chaveiro de login. Abre um formulário onde você informa o usuário e a senha, marca que entende o compromisso e aperta **Validar e salvar**. A senha é conferida com o macOS antes de ser guardada.
- **Como funciona o acesso de administrador:** quatro cartões curtos que resumem as regras abaixo.

### 5. Menu do Finder

O Easy Mount EFI inclui uma extensão do Finder. Clique com o botão direito em um volume, em uma pasta ou em um disco na barra lateral do Finder, e se esse disco tiver uma partição EFI você verá **Montar partição EFI** ou **Desmontar partição EFI**, conforme o estado atual. A ação é executada pelo app.

A extensão precisa estar ativada nos Ajustes do Sistema (procure Finder em Extensões; o caminho exato depende da sua versão do macOS). Pedidos que chegam ao app por qualquer outro meio que não a própria extensão, por exemplo um link com o esquema `easymountefi://`, sempre pedem a sua confirmação antes.

## Como o app obtém direitos de administrador

Montar, desmontar e ejetar exigem direitos de administrador. Listar discos e fazer backups, não. Há três formas de fornecê-los, e quem escolhe é você.

| Método | Como funciona | Compromisso |
|---|---|---|
| **Diálogo de senha do macOS** (padrão) | O macOS mostra o próprio diálogo de autenticação. A autorização é reaproveitada nas operações seguintes, e o macOS a expira depois de cerca de 5 minutos. | Nada é guardado. Você digita a senha de novo quando a autorização expira. |
| **Helper privilegiado** (opcional) | Um pequeno serviço em segundo plano registrado pelo macOS. Ele é aprovado uma vez em Ajustes do Sistema > Geral > Itens de Login, e depois disso não é preciso senha. | Ele roda com direitos elevados, por isso é propositalmente minúsculo. Veja os limites abaixo. |
| **Senha salva** (opcional) | Sua senha de administrador fica no chaveiro de login e é usada só para operações de disco protegidas. É ignorada enquanto o helper está ativo. | Prática, mas menos segura que as outras duas. Desligar a opção apaga a senha salva. |

**O que o helper pode fazer, e nada além disso:**

- Montar uma partição EFI (leitura e escrita ou somente leitura) e desmontá-la.
- Ejetar um disco externo que não seja aquele de onde você iniciou.
- Ele não executa comandos arbitrários. O app envia só uma operação e um identificador de disco, e o helper confere o alvo de novo por conta própria: partições precisam ser partições EFI, e discos precisam ser inteiros, externos e diferentes do disco de inicialização.
- Ele só aceita conexões deste app (a assinatura de código é verificada nos dois lados) e encerra sozinho depois de cerca de 45 segundos sem uso.

## Regras de segurança embutidas

- O disco de onde você iniciou e os discos internos não podem ser ejetados.
- Ejetar sempre vale para o disco inteiro, então pede confirmação por padrão.
- Desmontar ao encerrar só mexe em partições que este app montou.
- Os backups são gravados primeiro em um arquivo temporário e nunca sobrescrevem um backup mais antigo se algo falhar.
- O único uso de rede é a verificação de atualizações, nas Releases do GitHub, e as atualizações são assinadas.

## Montagem somente leitura

Se uma partição não pode ser montada em leitura e escrita, o app a monta somente para leitura para você ainda poder lê-la e fazer o backup. Ele mostra a etiqueta laranja **Somente leitura** no cartão e, se as notificações estiverem ligadas, uma mensagem. Você não conseguirá salvar alterações no `config.plist` enquanto ela ficar assim. Uma montagem somente leitura pode indicar que o sistema de arquivos precisa de reparo; rodar o Primeiros Socorros do Utilitário de Disco na partição é um bom primeiro passo.

## Idiomas

Inglês, português (Brasil), espanhol, russo e chinês simplificado. Escolha um em **Ajustes > Preferências > Idioma**, ou deixe **Padrão do sistema**. O app reinicia para aplicar a mudança. O menu do Finder segue o idioma do macOS, e não esta opção.

## Solução de problemas

- **“O Spotlight ainda está indexando este volume”:** aguarde alguns segundos e tente de novo.
- **O desmonte falha e cita outro app:** feche os apps ou as janelas do Finder que estão usando arquivos da partição EFI.
- **O menu do Finder não aparece:** ative a extensão do Finder nos Ajustes do Sistema. Ele só aparece para discos que têm uma partição EFI.
- **Uma partição não aparece na lista:** só discos físicos com partição EFI são listados. Imagens de disco são ignoradas, e partições de sistema que não podem ser montadas mostram **SISTEMA**.
- **A senha é pedida de novo depois de alguns minutos:** o macOS expira a autorização depois de cerca de 5 minutos. Use o helper privilegiado para evitar isso.
- **O helper para de funcionar depois de mover ou atualizar o app:** desligue e ligue de novo em **Ajustes > Segurança**, e mantenha o app na pasta Aplicativos.
- **Idioma errado:** mude em **Ajustes > Preferências > Idioma**.

## Apoie o projeto

[](https://github.com/Mirone/Easy-Mount-EFI)Se o app economiza o seu tempo, há um QR code do PayPal em **Informações do app > Doar**. Obrigado!

Copyright © 2026 Mirone. Todos os direitos reservados.
