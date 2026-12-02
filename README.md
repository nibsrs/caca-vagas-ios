# Vagas (iOS) — IPA para o Sideloadly

App nativo mínimo (SwiftUI + WKWebView) que abre o Caça-Vagas publicado em https://caca-vagas-mu.vercel.app.
Vagas e visual atualizam sozinhos: **não precisa gerar um IPA novo** a cada mudança do site.
Links de vaga abrem fora do app (o do LinkedIn abre no app do LinkedIn).

O IPA é compilado na nuvem (GitHub Actions, Mac virtual), **sem assinatura**. Quem assina é o Sideloadly, com o seu Apple ID.

## 1. Subir esta pasta para o GitHub
1. GitHub Desktop → File → **Add local repository** → escolha a pasta `CACA-VAGAS-IOS` (se pedir, "create a repository").
2. Branch `main`. Faça o commit e clique em **Publish repository** (pode ser **privado**).

## 2. Gerar o IPA
1. No GitHub, abra o repositório → aba **Actions** → **Gerar IPA** → **Run workflow**. (Também roda sozinho a cada push.)
2. Espere uns 5 a 10 minutos. Quando ficar verde, abra a execução e baixe o arquivo **Vagas-ipa** (um .zip). Dentro está o `Vagas.ipa`.
3. Se ficar vermelho, copie o erro do passo que falhou e mande para o Claude.

## 3. Instalar com o Sideloadly
1. Conecte o iPhone ao PC e abra o Sideloadly.
2. Arraste o `Vagas.ipa` para a janela, informe o seu Apple ID e clique em **Start**.
3. No iPhone: Ajustes → Geral → **VPN e Gerenciamento de Dispositivo** → confie no seu Apple ID.
4. iOS 16 ou mais novo: Ajustes → Privacidade e Segurança → **Modo de Desenvolvedor** → ligar (reinicia o iPhone).

## Limites do Apple ID gratuito (regras da Apple)
- O app **expira em 7 dias**; reabra o Sideloadly e instale de novo (ou use "Auto refresh"). Os dados no app são mantidos se for só reinstalação por cima.
- No máximo 3 apps de Apple ID gratuito ativos ao mesmo tempo.
- Sem verificação de segurança do app pela Apple.

## Se quiser mudar
- Endereço do site: `Sources/WebContainer.swift` (`appURL`).
- Nome na tela: `project.yml` (`CFBundleDisplayName`).
- Ícone: `Assets.xcassets/AppIcon.appiconset/icon-1024.png` (1024x1024, sem transparência).
