# Ficha de Treino

> O app Android que eu uso na academia: treino do dia, carga de cada série, recordes, descanso cronometrado e lembretes. Feito para me tirar de casa e me levar à academia.
>
> *The Android app I use at the gym: today's workout, weights per set, personal records, rest timer and reminders.*

<p align="center">
  <img src="prints/01-hoje-light.png" width="24%" alt="Tela inicial com o treino B de quarta-feira e o botão para começar.">
  <img src="prints/02-treino-light.png" width="24%" alt="Treino em andamento, com a carga de cada série.">
  <img src="prints/05-recorde-light.png" width="24%" alt="Série marcada como recorde.">
  <img src="prints/12-resumo-light.png" width="24%" alt="Resumo do fim do treino com séries, volume, duração e recordes.">
</p>

[Português](#português) · [English](#english) · [Baixar o APK](../../releases/latest) · [Portfólio](https://www.davicardoso.dev/) · [devlog](https://devlog.davicardoso.dev/)

---

## Português

App Android pessoal (pacote `com.davicardoso.fichatreino`, Android 7 ou mais novo). A interface é uma página única dentro de um WebView, com uma parte nativa pequena em Java para o que uma página não consegue fazer sozinha: alarme exato no fim do descanso, vibração com a tela desligada, notificação com contagem e lembretes de treino com o app fechado.

Versão atual: **2.2**. O APK de cada versão fica nos [Releases](../../releases).

### O que faz

- Abre no treino do dia, ligado ao dia da semana.
- Guarda a carga de cada série, avisa quando bato um recorde e mostra a evolução por exercício.
- Conta o descanso entre séries; o celular vibra no fim mesmo com a tela desligada.
- Sugere subir 2,5 kg quando fechei todas as séries da última vez.
- Lembra do treino no horário marcado, com o app fechado.
- Tudo fica no aparelho, sem conta e sem internet.

### Stack

| Camada | Tecnologias |
|---|---|
| Interface | HTML, CSS e JavaScript puro num único `src/app.html`, sem framework, dentro de um WebView |
| Nativo | Java: ponte com o JavaScript, alarme exato, vibração, notificação e receivers que rearmam os lembretes |
| Dados | `localStorage` do WebView, no mesmo formato desde a versão 1.3 |
| Build | Python (embute a fonte e alinha o APK), apktool e apksigner |
| Sem Android SDK | Java compilado com `javac` e convertido em smali por um tradutor próprio em Python |
| Testes | Playwright |

### Como gerar o APK

Ferramentas (uma vez): `npm install @postar/apktool-node aaptjs3`, Java (JDK) e Python 3.

    python3 src/build.py src/app.html src/bricolage.woff2 android/assets/index.html
    java -jar node_modules/@postar/apktool-node/lib/apktool.jar b android -o unsigned.apk
    python3 src/zipalign.py unsigned.apk aligned.apk
    java -jar node_modules/@postar/apktool-node/lib/apksigner.jar sign --ks SUA-CHAVE.jks \
      --ks-pass env:FICHA_KS_SENHA --key-pass env:FICHA_KS_SENHA --ks-key-alias "$FICHA_KS_ALIAS" \
      --out FichaDeTreino-X.Y.apk aligned.apk

A chave de assinatura não está no repositório. Para gerar o seu próprio APK, crie uma chave com o `keytool` do JDK. Um APK assinado com outra chave não atualiza o app instalado a partir dos Releases: é preciso desinstalar antes, e o histórico se perde.

A versão fica em `android/apktool.yml` (`versionCode` e `versionName`).

#### Se mexer na parte nativa (`nativo/java`)

Precisa do `android.jar` (API 33) só para compilar:

    javac -encoding UTF-8 -source 8 -target 8 -cp android.jar -d cls nativo/java/com/davicardoso/fichatreino/*.java
    python3 nativo/class2smali.py android/smali cls/com/davicardoso/fichatreino/*.class

O `class2smali.py` cobre só as instruções que este código usa e exige métodos pequenos (variáveis + pilha até 16). Com um Android SDK instalado, o caminho normal (d8) substitui esse passo.

### Estrutura do código

```
src/app.html          o app inteiro: telas, dados, voz e agendamento dos lembretes
src/build.py          embute a fonte e gera android/assets/index.html
src/zipalign.py       alinhamento do APK, em Python
src/test.js, test2.js testes com Playwright
src/shots.js          capturas de tela
android/              projeto do apktool: manifesto, smali, ícones, cores e layout da notificação
nativo/java/          a parte nativa em Java (descanso, notificação, lembretes)
nativo/class2smali.py tradutor de .class para smali
prints/               capturas das telas, claro e escuro
```

Os scripts de teste abrem o app gerado em `file:///home/claude/out/index.html`, o caminho do ambiente onde foram escritos. Ajuste para onde estiver o seu `index.html`.

### Hábitos Atômicos (versão 2.2)

Tudo em `src/app.html`, a não ser os lembretes, que têm parte nativa.

| Conceito do livro | No app | Onde no código |
|---|---|---|
| Intenção de implementação | "Quando e onde" na edição do treino: horário e local | `whenHtml`, `whenTxt`, `intentLine`, campo `plan.when` |
| Empilhamento de hábitos | "Logo depois de…" (gatilho), no mesmo bloco | `plan.when.g` |
| Identidade / votos | Cada treino é um voto numa frase escolhida | `votes`, `voteCard`, `habitCard`, campo `me.id` |
| Regra dos dois minutos | Botão "Dia ruim? Faz só o mínimo": meta de aquecimento + 1 exercício | `startSession(pid, true)`, `ses.mini`, `log.mini` |
| Nunca falhar duas vezes | Aviso no topo se faltou o último treino marcado; meta semanal tolera um furo com 3+ treinos | `missRun`, `homeVoice`, `weekGoal` |
| Rastreador de hábitos | Sequência de semanas na meta e corrente das últimas 8 semanas (tela Semana) | `streak`, `weekDone`, `habitCard` |
| Recompensa imediata | Resumo final com frase, voto e "Pra próxima vez" | `finish`, `done` (S.sum.vz, vote, nx) |
| Progresso visível | % do treino no topo; avisos de metade, 75% e último exercício | `setProg`, `milestone` |
| Cachinhos Dourados | "Tenta +2,5 kg?" quando fechou todas as séries da última vez | `upFor`, `dsf`, `applyUp`, `ses.ex[id].up/upd` |
| Lembrete (deixa óbvio) | Notificação no horário com o app fechado | `schedule()` na página + `Remind`/`RemindReceiver` no Android |

**A voz do app:** o banco de frases fica em `VOZ` (umas 230 frases em 25 situações). `say(cat, vars, ctx)`
sorteia evitando as últimas usadas (histórico em `vh`), só usa frases cujas lacunas `{h}`, `{l}`, `{t}`…
têm valor, e com `ctx` mantém a mesma frase enquanto o app está aberto. `sayMany` gera várias de uma vez
para os lembretes.

**Lembretes:** `schedule()` monta os próximos 16 treinos com horário (até 28 dias), já com as frases
sorteadas (normal e "não falhe duas vezes"), e chama `Android.setReminders(json)`. Roda ao abrir o app,
ao salvar um treino e ao finalizar um treino. O nativo (`Remind`) guarda o JSON em SharedPreferences
`remind`, arma o alarme do próximo, pula se `lastDone >= day` e usa `textMissed` se `lastDone < prev`.
`RemindReceiver` também rearma após reiniciar o celular e após atualizar o app.
Os arquivos Java em `nativo/java` descrevem essa lógica; o smali da 2.2 (`Remind.smali`,
`RemindReceiver.smali` e o método `setReminders` no fim de `Bridge.smali`) foi escrito à mão, não
gerado pelo `class2smali.py`.

### Dados

Tudo fica no `localStorage` do WebView, na chave `ficha-treino-v5`, no mesmo
formato desde a 1.3. Campos opcionais novos: `ses.t0` (início do treino) e
`log.dur` (duração em minutos). Na 2.2: `plan.when` (`t` horário, `l` local, `g` gatilho),
`me.id` (frase de identidade), `vh` (histórico de frases usadas), `ses.mini`, `ses.back`,
`ses.ex[id].up/upd` (sugestão de carga), `rest.id` e `log.mini`.
### Como foi feito

O código foi escrito com o Claude, assistente de IA da Anthropic, a partir das minhas decisões: o que o app faz, como cada tela funciona e a cara que ele tem. Eu uso o app em todo treino, e cada versão nasceu de algo que me incomodou no uso.

### Links

- [Portfólio](https://www.davicardoso.dev/), com a história do projeto
- [devlog](https://devlog.davicardoso.dev/), com notas sobre como os projetos são feitos

---

## English

A personal Android app (package `com.davicardoso.fichatreino`, Android 7+). The interface is a single page inside a WebView, with a small native Java part for what a page can't do on its own: exact alarms at the end of the rest timer, vibration with the screen off, a countdown notification and workout reminders while the app is closed. The interface is in Brazilian Portuguese.

Current version: **2.2**. APKs are in [Releases](../../releases).

### What it does

- Opens on today's workout, tied to the day of the week.
- Stores the weight of every set, flags personal records and charts progress per exercise.
- Times the rest between sets; the phone vibrates at the end even with the screen off.
- Suggests adding 2.5 kg when all sets were completed last time.
- Reminds me at the planned time, with the app closed.
- Everything stays on the device: no account, no internet.

### Stack

| Layer | Technologies |
|---|---|
| Interface | HTML, CSS and plain JavaScript in a single `src/app.html`, no framework, inside a WebView |
| Native | Java: JavaScript bridge, exact alarms, vibration, notification and receivers that re-arm reminders |
| Data | WebView `localStorage`, same format since version 1.3 |
| Build | Python (embeds the font and aligns the APK), apktool and apksigner |
| No Android SDK | Java compiled with `javac` and turned into smali by a small Python translator |
| Tests | Playwright |

### Building

See the Portuguese section above for the exact commands: `src/build.py`, apktool, `src/zipalign.py` and apksigner. The signing key is not in the repository; create your own with the JDK's `keytool`. An APK signed with another key won't update an install from Releases.

### Code structure

Same as the Portuguese section: `src/app.html` holds the whole app, `android/` is the apktool project, `nativo/` holds the Java sources and the class→smali translator.

### How it was made

The code was written with Claude, Anthropic's AI assistant, based on my decisions: what the app does, how each screen works and how it looks. I use it at every workout, and each version came from something that bothered me in real use.

### Links

- [Portfolio](https://www.davicardoso.dev/) (in Portuguese)
- [devlog](https://devlog.davicardoso.dev/) (in Portuguese)
