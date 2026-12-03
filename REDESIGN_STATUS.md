# Estado do redesign da Home do passageiro

Última atualização: 2026-12-03

## Estado atual para retomada

- O redesign desenvolvido com Google Stitch foi reprovado e está suspenso para alterações visuais.
- A Home original do passageiro foi restaurada seletivamente a partir do checkpoint `a930528`, incluindo o card de solicitação de corrida em desenvolvimento.
- A restauração foi registrada no commit `0cbd995` (`revert: restore original passenger home`) e enviada à branch remota `main` sem force push.
- O workflow do GitHub Actions e a compilação em nuvem foram preservados; a execução disparada pelo commit `0cbd995` ainda estava em andamento no encerramento desta sessão.
- Os arquivos do redesign (`lib/design_system.dart` e `lib/home_redesign.dart`) permanecem preservados no histórico Git como referência da versão reprovada, mas não são importados nem renderizados pela aplicação.
- Não foram feitas novas alterações estéticas, nem alteradas autenticação, mapas, integrações ou regras de negócio.

Retomada da sessão: o checkpoint `d556feb` foi confirmado. O Flutter SDK local foi localizado em `C:\Users\Usuario\Documents\Codex\work\flutter-sdk` e o caminho foi registrado no PATH do usuário. Versões confirmadas: Flutter 3.35.6 e Dart 3.9.2.

## Objetivo atual

Implementar inicialmente a nova Home do passageiro do eMove em Flutter, usando o design aprovado no Google Stitch como referência. As demais telas ainda não foram alteradas.

## Alterações realizadas

- `lib/design_system.dart`
  - Criado Design System centralizado com tokens oficiais do eMove.
  - Temas claro e escuro.
  - Cores principais: `#003E2F`, `#24D995`, `#FFFFFF`.
  - Superfícies, bordas, tipografia, espaçamento, estados de foco e navegação Material 3.
  - `emoveThemeMode` permite alternar o tema durante a execução.

- `lib/home_redesign.dart`
  - Criada nova Home nativa Flutter, sem HTML/WebView.
  - Cabeçalho com logo, perfil, notificações e alternância de tema.
  - Card de origem/destino e CTA “Pedir eMove”.
  - Mapa visual nativo com `CustomPainter`, rota e indicadores.
  - Seleção de modalidades com estados selecionado/não selecionado.
  - Locais salvos e navegação preparada para uso com uma mão.

- `lib/main.dart`
  - MaterialApp passou a usar os temas globais claro/escuro.
  - Shell do passageiro passou a renderizar a nova Home.
  - Navegação existente para Viagens, Carteira, Perfil e Caixa de entrada foi preservada.
  - Home antiga foi mantida como `LegacyPassengerHome` para facilitar rollback/comparação.

## Checkpoints Git

- `a930528` — `chore: checkpoint before passenger home redesign`
  - Estado anterior à implementação da nova Home.
- Este commit — checkpoint de retomada da implementação atual.

## Verificações concluídas

- `dart format` executado nos três arquivos alterados/criados.
- `git diff --check` sem erros de whitespace.
- Código revisado estaticamente após a separação dos componentes.

## Problemas encontrados

- `flutter` e `dart` não estavam no PATH inicialmente; foi localizada uma instalação em `C:\Users\Usuario\Documents\Codex\work\flutter-sdk`.
- O Flutter tentou acessar `C:\Users\Usuario\AppData\Roaming\.dart-tool\dart-flutter-telemetry-session.json` e recebeu `Acesso negado`.
- A resolução de dependências falhou por falta de acesso à rede/DNS para `pub.dev` e GitHub.
- Por isso, `flutter analyze`, testes e build não foram concluídos nesta sessão.
- `android/.kotlin/` contém artefatos gerados não rastreados e foi deixado fora do checkpoint.

Na retomada, `flutter pub get --offline` confirmou que `flutter_lints` não está no cache. Com rede habilitada, o Pub consultou pub.dev mas encerrou com código nativo `-1073741816` antes de concluir. As tentativas `flutter analyze --no-pub`, `flutter test --no-pub` e `flutter build apk --debug --no-pub` não produziram resultado conclusivo; o processo de validação foi interrompido para evitar deixar tarefas presas.

## Diagnóstico e resolução ambiental — retomada posterior

- Acesso HTTPS via `curl` a `https://pub.dev/api/packages/flutter_lints` respondeu HTTP 200; não foi identificado erro de certificado ou proxy configurado.
- O Dart Pub falhava com `-1073741816` ao fazer o primeiro GET para pub.dev. O cache persistente foi criado em `C:\Users\Usuario\Documents\Codex\work\pub-cache` e preenchido com as versões fixadas em `pubspec.lock`, sem alterar versões nem remover dependências.
- O SDK Flutter tinha `packages/flutter_web_plugins` removido no Git interno. Com autorização explícita, somente esse diretório foi restaurado a partir de `HEAD`; a versão Flutter/Dart foi preservada.
- `flutter pub get --offline` concluiu com sucesso e atualizou apenas content-hashes do `pubspec.lock`.
- O teste legado foi corrigido para inicializar `EmoveApp` em vez do template inexistente `MyApp`.
- `flutter analyze --no-fatal-infos --no-fatal-warnings` passou com código 0. Permanecem avisos/depreciações preexistentes em `main.dart`.
- `flutter test` compila até a etapa de iniciar `flutter_tester.exe`, mas o Windows/App Control bloqueia esse executável.
- `flutter build apk --debug` chega ao Gradle, mas falha ao baixar Gradle 8.14 por `UnknownHostException: services.gradle.org`. O arquivo Gradle não está disponível em cache local.
- ADB está instalado, porém o daemon não iniciou nesta sessão (`could not read ok from ADB Server`), portanto não houve instalação/execução visual no dispositivo.

## Pendências ambientais — diagnóstico final

- `flutter_tester.exe` é um binário não assinado e é bloqueado pelo Windows App Control quando o teste tenta iniciá-lo. A leitura dos logs Code Integrity/AppLocker exigiu privilégios administrativos. A solução segura é uma exceção de allow-list para este binário/caminho específico, ou execução dos testes em um ambiente de desenvolvimento aprovado; não desativar globalmente o App Control.
- Gradle 8.14 foi baixado da distribuição oficial `https://services.gradle.org/distributions/gradle-8.14-all.zip`, extraído no cache isolado e validado com SHA-256 `EFE9A3D147D948D7528A9887FA35ABCF24CA1A43AD06439996490F77569B02D1`.
- O build Android encontra o Gradle local, mas permanece sem progresso no daemon durante `assembleDebug`, inclusive fora do sandbox. Nenhum APK foi produzido.
- ADB foi resolvido fora do sandbox com diretório de configuração gravável; `adb start-server` iniciou e detectou o Samsung SM-G990E (`RXCT20189CL`).
- O APK só pode ser instalado após o build concluir. A avaliação visual via navegador exigiria adicionar a plataforma Web ao projeto, que ainda não está configurada; isso deve ser feito apenas como alternativa explícita ao build Android.

### Intervenção manual necessária

1. Solicitar ao administrador do Windows uma regra App Control permitindo `flutter_tester.exe` em `C:\Users\Usuario\Documents\Codex\work\flutter-sdk\bin\cache\artifacts\engine\windows-x64\flutter_tester.exe`, preferencialmente por hash/caminho específico.
2. Se o Gradle continuar sem progresso, executar o build em um terminal Windows normal com o cache `C:\Users\Usuario\Documents\Codex\work\gradle-home` e acesso permitido aos repositórios Google/Maven; não é necessário reinstalar o SDK.

## GitHub Actions

- Remote configurado: `https://github.com/contatoraulwag-glitch/emove-app.git`.
- `git ls-remote` confirmou acesso ao remote e as branches `main` e `master`.
- A visibilidade privada não foi confirmada pela API nesta sessão, pois não há GitHub CLI/API autenticada disponível; não foi criado nem conectado outro repositório.
- `.github/workflows/build-apk.yml` foi atualizado para Flutter 3.35.6/Dart 3.9.2, `dart format`, `flutter analyze`, `flutter test`, `flutter build apk --debug` e upload do artefato `emove-apk` por 14 dias.
- O workflow usa somente `contents: read` e não contém tokens, credenciais ou segredos.

## Pendências para a próxima sessão

1. Confirmar a conclusão da execução do GitHub Actions disparada pelo commit `0cbd995` e verificar o artefato `emove-apk`.
2. Validar visualmente a Home original no APK gerado, incluindo o card de solicitação de corrida.
3. Retomar o desenvolvimento visual a partir da interface original, sem utilizar Stitch para novas alterações até nova decisão.
4. Só depois da validação da Home, avançar para as demais telas.

## Regra de segurança

Não modificar as demais telas até a Home ser validada visualmente. Preservar autenticação, navegação, mapas, Supabase, permissões e regras de negócio existentes.
