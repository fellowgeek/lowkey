# Automatic writing profiles

LowKey chooses a profile from the macOS bundle ID of the app in focus when you start dictating. Apple Intelligence cleanup applies the selected profile when available. An unknown or unavailable bundle ID uses **Everyday**.

Automatic sees the host app. Browser tabs inherit the browser’s **Everyday** profile. Command-line tools inherit their terminal’s profile, which is **Coding** for recognized terminals. Choose **AI Prompts** in the waveform menu when you want that profile in a browser tab or terminal.

## Coverage

The catalog covers 500 bundle IDs. Separate app editions with different IDs each have an entry. Different app names that share an ID use the same profile.

| Profile | Bundle IDs | What it’s used for |
| --- | ---: | --- |
| [AI Prompts](#ai-prompts) | 100 | AI assistants, model chats, coding-agent clients, and prompt-driven image tools. |
| [Conversation](#conversation) | 100 | Direct messages, team chat, social clients, and meeting chat. |
| [Writing](#writing) | 100 | Email, notes, documents, and other long-form writing. |
| [Coding](#coding) | 100 | Editors, IDEs, terminals, database clients, and API tools. |
| [Everyday](#everyday) | 100 | Browsers, task lists, design and media apps, and general-purpose utilities. |

## How the list was researched

The December 2026 catalog prioritized popular Mac apps using 365 days of Homebrew install events, Mac category charts, and the U.S. Mac App Store free chart. Built-in apps and distinct versions in common use are included. Homebrew counts installs, upgrades, and reinstalls from participating users. The App Store chart reflects one storefront. [Homebrew install analytics](https://formulae.brew.sh/analytics/cask-install/365d/) · [State of Mac category charts](https://stateofmac.com/category/) · [U.S. Mac App Store free chart](https://itunes.apple.com/us/rss/topfreemacapps/limit=200/json)

For AI apps, the Mac install data was cross-checked against consumer AI rankings and a Mac AI desktop app directory. Bundle IDs came from Mac app metadata, vendor or project packaging files, and Homebrew casks. [Consumer AI web and mobile rankings](https://a16z.com/100-gen-ai-apps-7/) · [Mac AI app comparison](https://www.macaiapps.com/compare/ai-chat-workspaces/) · [Homebrew cask metadata](https://formulae.brew.sh/docs/api/#list-metadata-for-all-homebrewcore-formulae-or-homebrewcask-casks)

[Matching rules in the source](../Sources/LowKey/AutomaticWritingProfiles.swift) · [Back to writing profiles](../README.md#writing-profiles)

## AI Prompts

| Mac app | Bundle ID |
| --- | --- |
| 5ire | `com.5ire.5ire` |
| AI ChatBot – Ask AI Assistant | `com.ms.codeassistant` |
| AI Chatbot・Ask AI Anything | `com.ai.chatbot.personalized` |
| AionUi | `com.aionui.app` |
| Alma | `com.yetone.alma` |
| Amp | `com.ampcode.amp.macos` |
| AnythingLLM | `com.anythingllm` |
| BoltAI | `co.podzim.boltai-mobile` |
| Buzz | `xyz.block.buzz.app` |
| Chatbox | `xyz.chatboxapp.app` |
| ChatGPT / Codex | `com.openai.codex` |
| ChatGPT Classic | `com.openai.chat` |
| ChatWise | `app.chatwise` |
| Cherry Studio | `com.kangfenmao.CherryStudio` |
| Clarc | `com.idealapp.Clarc` |
| Claude | `com.anthropic.claudefordesktop` |
| Cline | `bot.cline.app` |
| Comfy Desktop | `com.todesktop.241012ess7yxs0e` |
| Commander | `com.krzyzanowskim.Commander` |
| Conductor | `com.conductor.app` |
| Core AI | `com.quantribution.coreai` |
| Craft Agents | `com.lukilabs.craft-agent` |
| Cue | `ai.manus.agents` |
| DeepChat | `com.wefonk.deepchat` |
| DeepSeek Harness | `com.deepseek.dsh` |
| DeepSeek Harness (community client) | `io.github.wheam.deepseek-harness` |
| DiffusionBee | `com.diffusionbee.diffusionbee` |
| Doubao | `com.bot.pc.doubao` |
| Draw Things | `com.liuliu.draw-things` |
| Eigent | `com.eigent.app` |
| Elephas | `com.kamban.elephas` |
| Elephas (Mac App Store) | `com.kamban.elephas-appstore` |
| Elvean | `com.introlabs.elvean` |
| Emdash | `com.emdash.stable` |
| Factory | `ai.factory.desktop` |
| Fello AI | `com.michallangmajer.HelloAI` |
| FlowDown | `wiki.qaq.flow` |
| Gemini | `com.google.GeminiMacOS` |
| Gemix | `com.coremind.gemai` |
| Ghostex | `com.madda.ghostex.gpui` |
| GitHub Copilot | `com.github.githubapp` |
| Glean Desktop | `com.glean.desktop` |
| Google Antigravity | `com.google.antigravity` |
| Goose | `com.electron.goose` |
| Grok Bot | `com.anysphere.sand` |
| Hermes Desktop | `com.nousresearch.hermes` |
| Highlight | `tv.medal.highlight` |
| Hive | `com.hive.app` |
| Image Playground | `com.apple.GenerativePlaygroundApp` |
| Jan | `jan.ai.app` |
| Kimi | `com.moonshot.kimichat` |
| Llama | `app.llama.Llama` |
| LM Studio | `ai.elementlabs.lmstudio` |
| LM Studio Bionic | `ai.elementlabs.bionic` |
| LobeHub | `com.lobehub.lobehub-desktop` |
| Local Studio | `org.local.studio.desktop` |
| Lumo | `me.proton.lumo-app` |
| macai | `notfullin.com.macai` |
| Maestri | `com.evercraftlabs.Maestro` |
| Maestro | `com.maestro.app` |
| Manus | `im.manus.desktop` |
| Microsoft 365 Copilot | `com.microsoft.m365copilot` |
| MindMac | `app.mindmac.macos` |
| Mirai | `com.mirai.tech.chat` |
| Mistral Vibe | `ai.mistral.lechat.desktop` |
| Mochi Diffusion | `com.joshua-park.Mochi-Diffusion` |
| Msty | `app.msty.app` |
| Msty Studio | `com.MstyStudio.app` |
| Nativ | `ai.neywalabs.nativ.mac` |
| Neural | `com.aichatbotgpt4.neural` |
| NextChat | `com.yida.chatgpt.next.web` |
| Nimbalyst | `com.stravu.crystal` |
| Nod | `dev.nod.desktop` |
| Ollama | `com.electron.ollama` |
| Ollamac | `com.kevinhermawan.Ollamac` |
| opcode | `opcode.asterisk.so` |
| Open WebUI | `com.openwebui.desktop` |
| OpenCat | `tech.baye.OpenCat` |
| OpenChamber | `ai.opencode.openchamber` |
| OpenClaw | `ai.openclaw.mac` |
| OpenCode | `ai.opencode.desktop` |
| OpenHuman | `com.openhuman.app` |
| OpenWork | `com.differentai.openwork` |
| Osaurus | `com.dinoki.osaurus` |
| Perplexity AI | `ai.perplexity.macv3` |
| Poe | `com.quora.poe.electron` |
| Qianwen | `com.alibaba.tongyi` |
| Reins | `dev.ibrahimcetin.reins` |
| Sculptor | `com.electron.sculptor` |
| Silkwave Chat | `ai.silkwave.chat.app` |
| Siri AI | `com.apple.campo` |
| Sozoro | `com.k9i.ccpocket` |
| Stability Matrix | `ai.lykos.stabilitymatrix` |
| T3 Code | `com.t3tools.t3code` |
| ThoughtDAG | `io.github.chenxiachan.thoughtdag` |
| vMLX | `net.vmlx.app` |
| Witsy | `com.nabocorp.witsy` |
| WorkBuddy | `com.tencent.workbuddy.mac` |
| WorkBuddy AI | `com.workbuddy.workbuddy-ai` |
| Yuanbao | `com.tencent.yuanbao` |

## Conversation

| Mac app | Bundle ID |
| --- | --- |
| accord | `red.evelyn.accord` |
| Adium | `com.adiumX.adiumX` |
| Aeronaut for Bluesky | `com.aeronautapp` |
| Alfaview | `com.alfaview.desktop` |
| All-in-One Messenger | `im.allinone.messenger` |
| Arattai | `com.zoho.arattai` |
| Beagle IM | `org.tigase.messenger.BeagleIM` |
| Beeper | `com.automattic.beeper.desktop` |
| Bria | `com.CounterPath_Corporation.Bria` |
| Chanty | `com.chanty.mac.chat` |
| ChatMate for Facebook | `net.coldx.mac.Facebook-AppStore` |
| ChatMate Pro for WhatsApp | `net.coldx.mac.ChatMate-Pro-for-WhatsApp-AppStore` |
| ChatWork | `com.electron.chatwork` |
| Delta Chat | `chat.delta.desktop.electron` |
| Dialpad | `com.electron.dialpad` |
| DingTalk | `com.alibaba.DingTalkMac` |
| Discord | `com.hnc.Discord` |
| Discord Canary | `com.hnc.DiscordCanary` |
| Discord Development | `com.hnc.DiscordDevelopment` |
| Discord PTB | `com.hnc.DiscordPTB` |
| Element | `im.riot.app` |
| FaceTime | `com.apple.FaceTime` |
| Ferdium | `com.ferdium.ferdium-app` |
| Flock | `to.go.osx` |
| FluffyChat | `im.fluffychat.app` |
| Fluxer | `app.fluxer` |
| Franz | `com.electron.franz` |
| Gather Town | `com.gather.Gather` |
| Halloy | `org.squidowl.halloy` |
| Ice Cubes | `com.thomasricouard.IceCubesApp` |
| Indigo for Bluesky & Mastodon | `com.soapboxsoftware.indigo` |
| Ivory | `com.tapbots.Ivory` |
| Jami | `cx.ring` |
| Jitsi | `org.jitsi.jitsi` |
| Jitsi Meet | `org.jitsi.jitsi-meet` |
| KakaoTalk | `com.kakao.KakaoTalkMac` |
| Kontur Talk | `kontur.talk` |
| Lark / Feishu | `com.electron.lark` |
| lifesize | `com.lifesize.cloud` |
| LimeChat | `net.limechat.LimeChat-AppStore` |
| LINE | `jp.naver.line.mac` |
| Linphone | `com.belledonnecommunications.linphone` |
| Loop | `Loop.Desktop` |
| Mastonaut | `app.mastonaut.mac` |
| Mattermost | `Mattermost.Desktop` |
| Messages | `com.apple.MobileSMS` |
| Micro.blog | `blog.micro.mac` |
| Microsoft Teams | `com.microsoft.teams2` |
| Mona 27 | `com.jonny.supermona` |
| Mona Classic | `com.jonny.mona` |
| Monal | `org.monal-im.prod.catalyst.monal` |
| Mumble | `net.sourceforge.mumble.Mumble` |
| NetEase POPO | `com.netease.game.popo` |
| Nheko | `io.github.nheko-reborn.nheko` |
| Olvid | `io.olvid.messenger` |
| Owla | `com.goldenowl.gochat` |
| QQ | `com.tencent.qq` |
| RingCentral | `com.ringcentral.glip` |
| Rocket.Chat | `chat.rocket` |
| Sable | `moe.sable.client` |
| Session | `com.loki-project.messenger-desktop` |
| Signal | `org.whispersystems.signal-desktop` |
| Signal Beta | `org.whispersystems.signal-desktop-beta` |
| SimpleX Chat | `chat.simplex.app` |
| sipgate | `com.sipgate.desktop` |
| Skyscraper | `com.cameronbanga.Skyscraper` |
| Slack | `com.tinyspeck.slackmacgap` |
| Social Stream | `socialstream.electron` |
| Stashcat | `de.heinekingmedia.stashcatdesktopmessenger` |
| Swift | `im.swift.Swift` |
| Swiftcord | `app.swiftcord` |
| TeamSpeak Beta | `com.teamspeak.6.client` |
| TeamSpeak Client | `com.teamspeak.TeamSpeak3` |
| Telegram A | `org.telegram.TelegramA` |
| Telegram Desktop | `com.tdesktop.Telegram` |
| Telegram for macOS | `ru.keepcoder.Telegram` |
| Telegram Lite | `org.telegram.desktop` |
| Tencent Meeting | `com.tencent.meeting` |
| Textual | `com.codeux.apps.textual` |
| Threema | `ch.threema.threema-desktop` |
| Threema Work | `ch.threema.threema-work-desktop` |
| Trillian | `com.ceruleanstudios.trillian.osx` |
| Twist | `com.twistapp.mac-sparkle.Twist` |
| Vesktop | `dev.vencord.vesktop` |
| Viber | `com.viber.osx` |
| VK Calls | `com.vk.calls.native.1` |
| VK Messenger | `com.vk.messages` |
| VooV Meeting | `com.tencent.tencentmeeting` |
| VSee | `com.vsee.VSee` |
| Webex | `Cisco-Systems.Spark` |
| Webex Meetings | `com.cisco.webexmeetingsapp` |
| WeChat for Mac | `com.tencent.xinWeChat` |
| WeChat Work | `com.tencent.WeWorkMac` |
| WhatsApp | `net.whatsapp.WhatsApp` |
| Wire | `com.wearezeta.zclient.mac` |
| Yandex Telemost | `ru.yandex.desktop.telemost` |
| Zalo | `com.vng.zalo` |
| Zoho Cliq | `com.zoho.cliq` |
| Zoom Workplace | `us.zoom.xos` |
| Zulip | `org.zulip.zulip-electron` |

## Writing

| Mac app | Bundle ID |
| --- | --- |
| AFFiNE | `pro.affine.app` |
| Agenda | `com.momenta.agenda.macos` |
| Airmail | `it.bloop.airmail2` |
| Airmail for Business | `com.airmailapp.btb2` |
| Anarlog | `com.hyprnote.stable` |
| Anytype | `com.anytype.anytype` |
| AppFlowy | `com.appflowy.appflowy.flutter` |
| Astro Editor | `is.danny.astroeditor` |
| Bear | `net.shinyfrog.bear` |
| Beaver Notes | `com.danielerolli.beaver-notes` |
| Canary Mail | `io.canarymail.mac` |
| Capacities | `io.capacities.app` |
| Craft | `com.lukilabs.lukiapp` |
| Day One | `com.bloombuilt.dayone-mac` |
| Dove | `email.dove` |
| eM Client | `com.emclient.mail.client` |
| Evernote | `com.evernote.Evernote` |
| Fastmail | `com.fastmail.mac.Fastmail` |
| Freeform | `com.apple.freeform` |
| FSNotes | `co.fluder.FSNotes` |
| GenOffice | `com.genoffice.app` |
| Goodnotes | `com.goodnotesapp.x` |
| Granola | `com.granola.app` |
| GridCraft | `ai.storyteller.gridcraft` |
| Hepta | `app.projectmeta.projectmeta` |
| iA Presenter | `net.ia.presenter` |
| iA Writer | `pro.writer.mac` |
| Joplin | `net.cozic.joplin-desktop` |
| Journal | `com.apple.journal` |
| Keynote | `com.apple.Keynote` |
| Keynote (iWork) | `com.apple.iWork.Keynote` |
| LibreOffice | `org.libreoffice.script` |
| Logseq | `com.electron.logseq` |
| MacDown 3000 | `app.macdown.macdown3000` |
| Mail | `com.apple.mail` |
| Mailbird (Mac App Store) | `com.getmailbird.mailbird.appstore` |
| MailMate | `com.freron.MailMate` |
| Mailspring | `com.mailspring.mailspring` |
| MarkEdit | `app.cyan.markedit` |
| Markpad | `com.alecdotdev.markpad` |
| MarkViewer | `com.markviewer.markviewer` |
| MDHero | `com.mdhero.app` |
| MiaoYan | `com.tw93.MiaoYan` |
| Microsoft Excel | `com.microsoft.Excel` |
| Microsoft OneNote | `com.microsoft.onenote.mac` |
| Microsoft Outlook | `com.microsoft.Outlook` |
| Microsoft PowerPoint | `com.microsoft.Powerpoint` |
| Microsoft Word | `com.microsoft.Word` |
| Mimestream | `com.mimestream.Mimestream` |
| Mozilla Thunderbird | `org.mozilla.thunderbird` |
| NetEase Mail Master | `com.netease.macmail` |
| Notability | `com.gingerlabs.Notability` |
| Notebooks | `com.aschmid.notebooks2` |
| NotePlan | `co.noteplan.NotePlan3` |
| Notes | `com.apple.Notes` |
| Noteshelf 3 | `com.fluidtouch.noteshelf3` |
| Notesnook | `com.streetwriters.notesnook` |
| Notion | `notion.id` |
| Notion Mail | `notion.mail.id` |
| Numbers | `com.apple.Numbers` |
| Numbers (iWork) | `com.apple.iWork.Numbers` |
| nvALT | `net.elasticthreads.nv` |
| Obsidian | `md.obsidian` |
| OmniOutliner | `com.omnigroup.OmniOutliner5` |
| ONLYOFFICE | `asc.onlyoffice.ONLYOFFICE` |
| Outline | `com.gorillized.outlinemac.standalone` |
| Pages | `com.apple.Pages` |
| Pages (iWork) | `com.apple.iWork.Pages` |
| PDF Expert | `com.readdle.PDFExpert-Mac` |
| PdfCraft | `ai.storyteller.pdfcraft` |
| PDFgear | `com.pdfeditor.pdfeditormac` |
| Plaud | `ai.plaud.desktop.plaud` |
| Proton Mail | `ch.protonmail.desktop` |
| RemNote | `io.remnote` |
| Scribus | `net.scribus` |
| Scrivener 3 | `com.literatureandlatte.scrivener3` |
| SideNotes | `com.apptorium.SideNotes-paddle` |
| Simplenote | `com.automattic.simplenote` |
| Simplenote (Mac App Store) | `com.automattic.SimplenoteMac` |
| SiYuan | `org.b3log.siyuan` |
| Skim | `net.sourceforge.skim-app.skim` |
| Spark | `com.readdle.SparkDesktop` |
| Spark Classic | `com.readdle.smartemail-Mac` |
| Standard Notes | `org.standardnotes.standardnotes` |
| Stickies | `com.apple.Stickies` |
| Superhuman | `com.superhuman.electron` |
| TextEdit | `com.apple.TextEdit` |
| Textus | `com.catvinci.textus` |
| TriliumNext Notes | `com.electron.triliumnext-notes` |
| Tuta Mail | `de.tutao.tutanota` |
| Typora | `abnerworks.Typora` |
| Ulysses | `com.ulyssesapp.mac` |
| Unibox | `com.eightloops.Unibox` |
| UpNote | `com.getupnote.desktop` |
| WorkFlowy | `com.workflowy.desktop` |
| WPS Office (China) | `com.kingsoft.wpsoffice.mac` |
| WPS Office (International) | `com.kingsoft.wpsoffice.mac.global` |
| XMind | `org.xmind.cathy.application` |
| Yuque | `com.yuque.app` |
| Zettlr | `com.zettlr.app` |

## Coding

| Mac app | Bundle ID |
| --- | --- |
| Alacritty | `org.alacritty` |
| Android Studio | `com.google.android.studio` |
| Another Redis Desktop Manager | `me.qii404.another-redis-desktop-manager` |
| Apifox | `cn.apifox.app` |
| Arduino IDE | `cc.arduino.IDE2` |
| Atlassian SourceTree | `com.torusknot.SourceTreeNotMAS` |
| BBEdit | `com.barebones.bbedit` |
| Beekeeper Studio | `io.beekeeperstudio.desktop` |
| Beyond Compare | `com.ScooterSoftware.BeyondCompare` |
| Bruno | `com.usebruno.app` |
| Charles | `com.xk72.Charles` |
| CLion | `com.jetbrains.CLion` |
| cmux | `com.cmuxterm.app` |
| Code AI Coding Assistant | `com.kodeora.lumen` |
| CodeEdit | `app.codeedit.CodeEdit` |
| CotEditor | `com.coteditor.CotEditor` |
| DataGrip | `com.jetbrains.datagrip` |
| DB Browser for SQLite | `net.sourceforge.sqlitebrowser` |
| DBeaver Community Edition | `org.jkiss.dbeaver.core.product` |
| DBX | `com.dbx.app` |
| Devin Desktop | `com.exafunction.windsurf` |
| electerm | `org.electerm.electerm` |
| Emacs | `org.gnu.Emacs` |
| Fork | `com.DanPristupov.Fork` |
| Ghostty | `com.mitchellh.ghostty` |
| GitButler | `com.gitbutler.app` |
| GitHub Desktop | `com.github.GitHubClient` |
| GitKraken | `com.axosoft.gitkraken` |
| Godot Engine | `org.godotengine.godot` |
| GoLand | `com.jetbrains.goland` |
| Google Antigravity IDE | `com.google.antigravity-ide` |
| Gram | `app.liten.Gram` |
| [Grok Build (formerly Cursor)](https://forum.cursor.com/t/cursor-is-now-grok-build/179623) | `com.todesktop.230313mzl4w4u92` |
| Hex Fiend | `com.ridiculousfish.HexFiend` |
| Hoppscotch | `io.hoppscotch.desktop` |
| HTTP Toolkit | `tech.httptoolkit.desktop` |
| Insomnia | `com.insomnia.app` |
| IntelliJ IDEA Ultimate | `com.jetbrains.intellij` |
| iTerm2 | `com.googlecode.iterm2` |
| JetBrains Air | `com.jetbrains.air` |
| JetBrains PhpStorm | `com.jetbrains.PhpStorm` |
| JetBrains Rider | `com.jetbrains.rider` |
| JupyterLab App | `com.electron.jupyterlab-desktop` |
| Kate | `org.kde.kate` |
| KDiff3 | `org.kde.KDiff3` |
| Kiro | `dev.kiro.desktop` |
| kitty | `net.kovidgoyal.kitty` |
| Klogg | `com.github.variar.klogg` |
| Lens | `com.electron.kontena-lens` |
| MacVim | `org.vim.MacVim` |
| Meld for macOS | `org.gnome.Meld` |
| Microsoft Visual Studio Code | `com.microsoft.VSCode` |
| Microsoft Visual Studio Code Insiders | `com.microsoft.VSCodeInsiders` |
| Mockoon | `com.mockoon.app` |
| MongoDB Compass | `com.mongodb.compass` |
| MQTT Explorer | `de.t7n.apps.mqtt-explorer` |
| MQTTAnalyzer | `de.rnd7.MQTTAnalyzer` |
| MQTTX | `com.electron.mqttx` |
| MySQL Workbench | `com.oracle.workbench.MySQLWorkbench` |
| Neovide | `com.neovide.neovide` |
| pgAdmin4 | `org.pgadmin.pgadmin4` |
| Postico | `at.eggerapps.Postico` |
| Postman | `com.postmanlabs.mac` |
| Proxyman | `com.proxyman.NSProxy` |
| PyCharm | `com.jetbrains.pycharm` |
| Qt Creator | `org.qt-project.qtcreator` |
| RabiAPI / Gotcha | `com.rabiapi.RabiAPI` |
| Reactotron | `com.reactotron.app` |
| Reqable | `com.reqable.macosx` |
| Rio | `com.raphaelamorim.rio` |
| RStudio | `com.rstudio.desktop` |
| Script Editor | `com.apple.ScriptEditor2` |
| Sequel Ace | `com.sequel-ace.sequel-ace` |
| SerialPort Pro | `cn.sonwa.SerialPort-Pro` |
| SourceGit | `com.sourcegit.app` |
| Sublime Merge | `com.sublimemerge` |
| Sublime Text | `com.sublimetext.4` |
| supacode | `app.supabit.supacode` |
| Tabby | `org.tabby` |
| TablePlus | `com.tinyapp.TablePlus` |
| TablePro | `com.TablePro` |
| Terminal | `com.apple.Terminal` |
| Termius | `com.termius-dmg.mac` |
| TextMate | `com.macromates.TextMate` |
| Thonny | `org.thonny.Thonny` |
| Trae | `com.trae.app` |
| Unity Editor | `com.unity3d.UnityEditor5.x` |
| Unity Hub | `com.unity3d.unityhub` |
| VSCodium | `com.vscodium` |
| Warp | `dev.warp.Warp-Stable` |
| Warp Preview | `dev.warp.Warp-Preview` |
| Wave Terminal | `dev.commandline.waveterm` |
| WebStorm | `com.jetbrains.WebStorm` |
| Wechat DevTools | `com.tencent.wechat.devtools` |
| WezTerm | `com.github.wez.wezterm` |
| Wireshark | `org.wireshark.Wireshark` |
| Xcode | `com.apple.dt.Xcode` |
| Yaak | `app.yaak.desktop` |
| ZCode | `dev.zcode.app` |
| Zed | `dev.zed.Zed` |

## Everyday

| Mac app | Bundle ID |
| --- | --- |
| 1Password | `com.1password.1password` |
| Affinity | `com.canva.affinity` |
| Alfred | `com.runningwithcrayons.Alfred` |
| AnyDesk | `com.philandro.anydesk` |
| App Store | `com.apple.AppStore` |
| Arc | `company.thebrowser.Browser` |
| Audacity 3 | `org.audacityteam.audacity` |
| Audacity 4 | `org.audacityteam.audacity4` |
| Bambu Studio | `com.bambulab.bambu-studio` |
| Bartender | `com.surteesstudios.Bartender` |
| BetterDisplay | `pro.betterdisplay.BetterDisplay` |
| BetterTouchTool | `com.hegenberg.BetterTouchTool` |
| Bitwarden | `com.bitwarden.desktop` |
| Blender | `org.blenderfoundation.blender` |
| Brave | `com.brave.Browser` |
| Calendar | `com.apple.iCal` |
| CapCut | `com.lemon.lvoverseas` |
| ChatGPT Atlas | `com.openai.atlas` |
| Chromium | `org.chromium.Chromium` |
| CleanShot | `pl.maketheweb.cleanshotx` |
| Comet | `ai.perplexity.comet` |
| Contacts | `com.apple.AddressBook` |
| CrossOver | `com.codeweavers.CrossOver` |
| Cyberduck | `ch.sudo.cyberduck` |
| DaVinci Resolve | `com.blackmagic-design.DaVinciResolveLite` |
| DaVinci Resolve Studio | `com.blackmagic-design.DaVinciResolveAppStore` |
| Docker Desktop | `com.docker.docker` |
| Dropbox | `com.getdropbox.dropbox` |
| DuckDuckGo | `com.duckduckgo.macos.browser` |
| Figma | `com.figma.Desktop` |
| Final Cut Pro | `com.apple.FinalCut` |
| Final Cut Pro (Apple Creator Studio) | `com.apple.FinalCutApp` |
| Finder | `com.apple.finder` |
| Firefox Developer Edition | `org.mozilla.firefoxdeveloperedition` |
| FreeCAD | `com.freecad.FreeCAD` |
| FreeMacSoft AppCleaner | `net.freemacsoft.AppCleaner` |
| GIMP | `org.gimp.gimp-3.2` |
| Google Chrome | `com.google.Chrome` |
| Google Drive | `com.google.drivefs` |
| Hammerspoon | `org.hammerspoon.Hammerspoon` |
| HandBrake | `fr.handbrake.HandBrake` |
| Ice | `com.jordanbaird.Ice` |
| IINA | `com.colliderli.iina` |
| iMovie | `com.apple.iMovieApp` |
| Inkscape | `org.inkscape.Inkscape` |
| Itsycal | `com.mowglii.ItsycalApp` |
| Karabiner Elements | `org.pqrs.Karabiner-Elements.Settings` |
| Keka | `com.aone.keka` |
| Krita | `org.krita` |
| LibreWolf | `io.gitlab.librewolf-community.librewolf` |
| Linear | `com.linear` |
| LocalSend | `org.localsend.localsendApp` |
| Loop | `com.MrKai77.Loop` |
| Maccy | `org.p0deje.Maccy` |
| Maps | `com.apple.Maps` |
| Microsoft Edge | `com.microsoft.edgemac` |
| Mozilla Firefox | `org.mozilla.firefox` |
| Mullvad VPN | `net.mullvad.vpn` |
| Music | `com.apple.Music` |
| Nextcloud | `com.nextcloud.desktopclient` |
| NordVPN | `com.nordvpn.macos` |
| Notion Calendar | `com.cron.electron` |
| OBS | `com.obsproject.obs-studio` |
| OneDrive | `com.microsoft.OneDrive` |
| OneDrive (Mac App Store) | `com.microsoft.OneDrive-mac` |
| Opera | `com.operasoftware.Opera` |
| OrbStack | `dev.kdrag0n.MacVirt` |
| Orca Slicer | `com.softfever3d.orca-slicer` |
| Orion Browser | `com.kagi.kagimacOS` |
| Photos | `com.apple.Photos` |
| Pixelmator Pro | `com.pixelmatorteam.pixelmator.x` |
| Pixelmator Pro (Apple Creator Studio) | `com.apple.pixelmator` |
| Podman Desktop | `io.podmandesktop.PodmanDesktop` |
| Preview | `com.apple.Preview` |
| QuickTime Player | `com.apple.QuickTimePlayerX` |
| Rancher Desktop | `io.rancherdesktop.app` |
| Raycast | `com.raycast.macos` |
| Rectangle | `com.knollsoft.Rectangle` |
| Reminders | `com.apple.reminders` |
| Safari | `com.apple.Safari` |
| Shottr | `cc.ffitch.shottr` |
| Spotify | `com.spotify.client` |
| Stats | `eu.exelban.Stats` |
| Steam | `com.valvesoftware.steam` |
| Syncthing | `com.github.xor-gate.syncthing-macosx` |
| System Settings | `com.apple.systempreferences` |
| Tailscale | `io.tailscale.ipn.macos` |
| Tailscale | `io.tailscale.ipn.macsys` |
| TeamViewer | `com.teamviewer.TeamViewer` |
| The Unarchiver | `cx.c3.theunarchiver` |
| Things 3 | `com.culturedcode.ThingsMac` |
| Todoist | `com.todoist.mac.Todoist` |
| Tor Browser | `org.torproject.torbrowser` |
| Tunnelblick | `net.tunnelblick.tunnelblick` |
| UTM | `com.utmapp.UTM` |
| Vivaldi | `com.vivaldi.Vivaldi` |
| VLC media player | `org.videolan.vlc` |
| Whisky | `com.isaacmarovitz.Whisky` |
| Windows App | `com.microsoft.rdc.macos` |
| WireGuard | `com.wireguard.macos` |
