extension WritingProfile {
    static func matching(_ bundleIdentifier: String?) -> Self {
        guard let bundleIdentifier else { return .everyday }
        return automaticProfiles[bundleIdentifier.lowercased()] ?? .everyday
    }

    // Keep the app names and bundle identifiers in docs/automatic-profiles.md in sync with this catalog.
    private static let automaticProfiles: [String: WritingProfile] = {
        let bundleIdentifiers: [WritingProfile: [String]] = [
            .prompting: [
                "com.5ire.5ire", // 5ire
                "com.ms.codeassistant", // AI ChatBot – Ask AI Assistant
                "com.ai.chatbot.personalized", // AI Chatbot・Ask AI Anything
                "com.aionui.app", // AionUi
                "com.yetone.alma", // Alma
                "com.ampcode.amp.macos", // Amp
                "com.anythingllm", // AnythingLLM
                "co.podzim.boltai-mobile", // BoltAI
                "xyz.block.buzz.app", // Buzz
                "xyz.chatboxapp.app", // Chatbox
                "com.openai.codex", // ChatGPT / Codex
                "com.openai.chat", // ChatGPT Classic
                "app.chatwise", // ChatWise
                "com.kangfenmao.CherryStudio", // Cherry Studio
                "com.idealapp.Clarc", // Clarc
                "com.anthropic.claudefordesktop", // Claude
                "bot.cline.app", // Cline
                "com.todesktop.241012ess7yxs0e", // Comfy Desktop
                "com.krzyzanowskim.Commander", // Commander
                "com.conductor.app", // Conductor
                "com.quantribution.coreai", // Core AI
                "com.lukilabs.craft-agent", // Craft Agents
                "ai.manus.agents", // Cue
                "com.wefonk.deepchat", // DeepChat
                "com.deepseek.dsh", // DeepSeek Harness
                "io.github.wheam.deepseek-harness", // DeepSeek Harness (community client)
                "com.diffusionbee.diffusionbee", // DiffusionBee
                "com.bot.pc.doubao", // Doubao
                "com.liuliu.draw-things", // Draw Things
                "com.eigent.app", // Eigent
                "com.kamban.elephas", // Elephas
                "com.kamban.elephas-appstore", // Elephas (Mac App Store)
                "com.introlabs.elvean", // Elvean
                "com.emdash.stable", // Emdash
                "ai.factory.desktop", // Factory
                "com.michallangmajer.HelloAI", // Fello AI
                "wiki.qaq.flow", // FlowDown
                "com.google.GeminiMacOS", // Gemini
                "com.coremind.gemai", // Gemix
                "com.madda.ghostex.gpui", // Ghostex
                "com.github.githubapp", // GitHub Copilot
                "com.glean.desktop", // Glean Desktop
                "com.google.antigravity", // Google Antigravity
                "com.electron.goose", // Goose
                "com.anysphere.sand", // Grok Bot
                "com.nousresearch.hermes", // Hermes Desktop
                "tv.medal.highlight", // Highlight
                "com.hive.app", // Hive
                "com.apple.GenerativePlaygroundApp", // Image Playground
                "jan.ai.app", // Jan
                "com.moonshot.kimichat", // Kimi
                "app.llama.Llama", // Llama
                "ai.elementlabs.lmstudio", // LM Studio
                "ai.elementlabs.bionic", // LM Studio Bionic
                "com.lobehub.lobehub-desktop", // LobeHub
                "org.local.studio.desktop", // Local Studio
                "me.proton.lumo-app", // Lumo
                "notfullin.com.macai", // macai
                "com.evercraftlabs.Maestro", // Maestri
                "com.maestro.app", // Maestro
                "im.manus.desktop", // Manus
                "com.microsoft.m365copilot", // Microsoft 365 Copilot
                "app.mindmac.macos", // MindMac
                "com.mirai.tech.chat", // Mirai
                "ai.mistral.lechat.desktop", // Mistral Vibe
                "com.joshua-park.Mochi-Diffusion", // Mochi Diffusion
                "app.msty.app", // Msty
                "com.MstyStudio.app", // Msty Studio
                "ai.neywalabs.nativ.mac", // Nativ
                "com.aichatbotgpt4.neural", // Neural
                "com.yida.chatgpt.next.web", // NextChat
                "com.stravu.crystal", // Nimbalyst
                "dev.nod.desktop", // Nod
                "com.electron.ollama", // Ollama
                "com.kevinhermawan.Ollamac", // Ollamac
                "opcode.asterisk.so", // opcode
                "com.openwebui.desktop", // Open WebUI
                "tech.baye.OpenCat", // OpenCat
                "ai.opencode.openchamber", // OpenChamber
                "ai.openclaw.mac", // OpenClaw
                "ai.opencode.desktop", // OpenCode
                "com.openhuman.app", // OpenHuman
                "com.differentai.openwork", // OpenWork
                "com.dinoki.osaurus", // Osaurus
                "ai.perplexity.macv3", // Perplexity AI
                "com.quora.poe.electron", // Poe
                "com.alibaba.tongyi", // Qianwen
                "dev.ibrahimcetin.reins", // Reins
                "com.electron.sculptor", // Sculptor
                "ai.silkwave.chat.app", // Silkwave Chat
                "com.apple.campo", // Siri AI
                "com.k9i.ccpocket", // Sozoro
                "ai.lykos.stabilitymatrix", // Stability Matrix
                "com.t3tools.t3code", // T3 Code
                "io.github.chenxiachan.thoughtdag", // ThoughtDAG
                "net.vmlx.app", // vMLX
                "com.nabocorp.witsy", // Witsy
                "com.tencent.workbuddy.mac", // WorkBuddy
                "com.workbuddy.workbuddy-ai", // WorkBuddy AI
                "com.tencent.yuanbao", // Yuanbao
            ],
            .conversation: [
                "red.evelyn.accord", // accord
                "com.adiumX.adiumX", // Adium
                "com.aeronautapp", // Aeronaut for Bluesky
                "com.alfaview.desktop", // Alfaview
                "im.allinone.messenger", // All-in-One Messenger
                "com.zoho.arattai", // Arattai
                "org.tigase.messenger.BeagleIM", // Beagle IM
                "com.automattic.beeper.desktop", // Beeper
                "com.CounterPath_Corporation.Bria", // Bria
                "com.chanty.mac.chat", // Chanty
                "net.coldx.mac.Facebook-AppStore", // ChatMate for Facebook
                "net.coldx.mac.ChatMate-Pro-for-WhatsApp-AppStore", // ChatMate Pro for WhatsApp
                "com.electron.chatwork", // ChatWork
                "chat.delta.desktop.electron", // Delta Chat
                "com.electron.dialpad", // Dialpad
                "com.alibaba.DingTalkMac", // DingTalk
                "com.hnc.Discord", // Discord
                "com.hnc.DiscordCanary", // Discord Canary
                "com.hnc.DiscordDevelopment", // Discord Development
                "com.hnc.DiscordPTB", // Discord PTB
                "im.riot.app", // Element
                "com.apple.FaceTime", // FaceTime
                "com.ferdium.ferdium-app", // Ferdium
                "to.go.osx", // Flock
                "im.fluffychat.app", // FluffyChat
                "app.fluxer", // Fluxer
                "com.electron.franz", // Franz
                "com.gather.Gather", // Gather Town
                "org.squidowl.halloy", // Halloy
                "com.thomasricouard.IceCubesApp", // Ice Cubes
                "com.soapboxsoftware.indigo", // Indigo for Bluesky & Mastodon
                "com.tapbots.Ivory", // Ivory
                "cx.ring", // Jami
                "org.jitsi.jitsi", // Jitsi
                "org.jitsi.jitsi-meet", // Jitsi Meet
                "com.kakao.KakaoTalkMac", // KakaoTalk
                "kontur.talk", // Kontur Talk
                "com.electron.lark", // Lark / Feishu
                "com.lifesize.cloud", // lifesize
                "net.limechat.LimeChat-AppStore", // LimeChat
                "jp.naver.line.mac", // LINE
                "com.belledonnecommunications.linphone", // Linphone
                "Loop.Desktop", // Loop
                "app.mastonaut.mac", // Mastonaut
                "Mattermost.Desktop", // Mattermost
                "com.apple.MobileSMS", // Messages
                "blog.micro.mac", // Micro.blog
                "com.microsoft.teams2", // Microsoft Teams
                "com.jonny.supermona", // Mona 27
                "com.jonny.mona", // Mona Classic
                "org.monal-im.prod.catalyst.monal", // Monal
                "net.sourceforge.mumble.Mumble", // Mumble
                "com.netease.game.popo", // NetEase POPO
                "io.github.nheko-reborn.nheko", // Nheko
                "io.olvid.messenger", // Olvid
                "com.goldenowl.gochat", // Owla
                "com.tencent.qq", // QQ
                "com.ringcentral.glip", // RingCentral
                "chat.rocket", // Rocket.Chat
                "moe.sable.client", // Sable
                "com.loki-project.messenger-desktop", // Session
                "org.whispersystems.signal-desktop", // Signal
                "org.whispersystems.signal-desktop-beta", // Signal Beta
                "chat.simplex.app", // SimpleX Chat
                "com.sipgate.desktop", // sipgate
                "com.cameronbanga.Skyscraper", // Skyscraper
                "com.tinyspeck.slackmacgap", // Slack
                "socialstream.electron", // Social Stream
                "de.heinekingmedia.stashcatdesktopmessenger", // Stashcat
                "im.swift.Swift", // Swift
                "app.swiftcord", // Swiftcord
                "com.teamspeak.6.client", // TeamSpeak Beta
                "com.teamspeak.TeamSpeak3", // TeamSpeak Client
                "org.telegram.TelegramA", // Telegram A
                "com.tdesktop.Telegram", // Telegram Desktop
                "ru.keepcoder.Telegram", // Telegram for macOS
                "org.telegram.desktop", // Telegram Lite
                "com.tencent.meeting", // Tencent Meeting
                "com.codeux.apps.textual", // Textual
                "ch.threema.threema-desktop", // Threema
                "ch.threema.threema-work-desktop", // Threema Work
                "com.ceruleanstudios.trillian.osx", // Trillian
                "com.twistapp.mac-sparkle.Twist", // Twist
                "dev.vencord.vesktop", // Vesktop
                "com.viber.osx", // Viber
                "com.vk.calls.native.1", // VK Calls
                "com.vk.messages", // VK Messenger
                "com.tencent.tencentmeeting", // VooV Meeting
                "com.vsee.VSee", // VSee
                "Cisco-Systems.Spark", // Webex
                "com.cisco.webexmeetingsapp", // Webex Meetings
                "com.tencent.xinWeChat", // WeChat for Mac
                "com.tencent.WeWorkMac", // WeChat Work
                "net.whatsapp.WhatsApp", // WhatsApp
                "com.wearezeta.zclient.mac", // Wire
                "ru.yandex.desktop.telemost", // Yandex Telemost
                "com.vng.zalo", // Zalo
                "com.zoho.cliq", // Zoho Cliq
                "us.zoom.xos", // Zoom Workplace
                "org.zulip.zulip-electron", // Zulip
            ],
            .writing: [
                "pro.affine.app", // AFFiNE
                "com.momenta.agenda.macos", // Agenda
                "it.bloop.airmail2", // Airmail
                "com.airmailapp.btb2", // Airmail for Business
                "com.hyprnote.stable", // Anarlog
                "com.anytype.anytype", // Anytype
                "com.appflowy.appflowy.flutter", // AppFlowy
                "is.danny.astroeditor", // Astro Editor
                "net.shinyfrog.bear", // Bear
                "com.danielerolli.beaver-notes", // Beaver Notes
                "io.canarymail.mac", // Canary Mail
                "io.capacities.app", // Capacities
                "com.lukilabs.lukiapp", // Craft
                "com.bloombuilt.dayone-mac", // Day One
                "email.dove", // Dove
                "com.emclient.mail.client", // eM Client
                "com.evernote.Evernote", // Evernote
                "com.fastmail.mac.Fastmail", // Fastmail
                "com.apple.freeform", // Freeform
                "co.fluder.FSNotes", // FSNotes
                "com.genoffice.app", // GenOffice
                "com.goodnotesapp.x", // Goodnotes
                "com.granola.app", // Granola
                "ai.storyteller.gridcraft", // GridCraft
                "app.projectmeta.projectmeta", // Hepta
                "net.ia.presenter", // iA Presenter
                "pro.writer.mac", // iA Writer
                "net.cozic.joplin-desktop", // Joplin
                "com.apple.journal", // Journal
                "com.apple.Keynote", // Keynote
                "com.apple.iWork.Keynote", // Keynote (iWork)
                "org.libreoffice.script", // LibreOffice
                "com.electron.logseq", // Logseq
                "app.macdown.macdown3000", // MacDown 3000
                "com.apple.mail", // Mail
                "com.getmailbird.mailbird.appstore", // Mailbird (Mac App Store)
                "com.freron.MailMate", // MailMate
                "com.mailspring.mailspring", // Mailspring
                "app.cyan.markedit", // MarkEdit
                "com.alecdotdev.markpad", // Markpad
                "com.markviewer.markviewer", // MarkViewer
                "com.mdhero.app", // MDHero
                "com.tw93.MiaoYan", // MiaoYan
                "com.microsoft.Excel", // Microsoft Excel
                "com.microsoft.onenote.mac", // Microsoft OneNote
                "com.microsoft.Outlook", // Microsoft Outlook
                "com.microsoft.Powerpoint", // Microsoft PowerPoint
                "com.microsoft.Word", // Microsoft Word
                "com.mimestream.Mimestream", // Mimestream
                "org.mozilla.thunderbird", // Mozilla Thunderbird
                "com.netease.macmail", // NetEase Mail Master
                "com.gingerlabs.Notability", // Notability
                "com.aschmid.notebooks2", // Notebooks
                "co.noteplan.NotePlan3", // NotePlan
                "com.apple.Notes", // Notes
                "com.fluidtouch.noteshelf3", // Noteshelf 3
                "com.streetwriters.notesnook", // Notesnook
                "notion.id", // Notion
                "notion.mail.id", // Notion Mail
                "com.apple.Numbers", // Numbers
                "com.apple.iWork.Numbers", // Numbers (iWork)
                "net.elasticthreads.nv", // nvALT
                "md.obsidian", // Obsidian
                "com.omnigroup.OmniOutliner5", // OmniOutliner
                "asc.onlyoffice.ONLYOFFICE", // ONLYOFFICE
                "com.gorillized.outlinemac.standalone", // Outline
                "com.apple.Pages", // Pages
                "com.apple.iWork.Pages", // Pages (iWork)
                "com.readdle.PDFExpert-Mac", // PDF Expert
                "ai.storyteller.pdfcraft", // PdfCraft
                "com.pdfeditor.pdfeditormac", // PDFgear
                "ai.plaud.desktop.plaud", // Plaud
                "ch.protonmail.desktop", // Proton Mail
                "io.remnote", // RemNote
                "net.scribus", // Scribus
                "com.literatureandlatte.scrivener3", // Scrivener 3
                "com.apptorium.SideNotes-paddle", // SideNotes
                "com.automattic.simplenote", // Simplenote
                "com.automattic.SimplenoteMac", // Simplenote (Mac App Store)
                "org.b3log.siyuan", // SiYuan
                "net.sourceforge.skim-app.skim", // Skim
                "com.readdle.SparkDesktop", // Spark
                "com.readdle.smartemail-Mac", // Spark Classic
                "org.standardnotes.standardnotes", // Standard Notes
                "com.apple.Stickies", // Stickies
                "com.superhuman.electron", // Superhuman
                "com.apple.TextEdit", // TextEdit
                "com.catvinci.textus", // Textus
                "com.electron.triliumnext-notes", // TriliumNext Notes
                "de.tutao.tutanota", // Tuta Mail
                "abnerworks.Typora", // Typora
                "com.ulyssesapp.mac", // Ulysses
                "com.eightloops.Unibox", // Unibox
                "com.getupnote.desktop", // UpNote
                "com.workflowy.desktop", // WorkFlowy
                "com.kingsoft.wpsoffice.mac", // WPS Office (China)
                "com.kingsoft.wpsoffice.mac.global", // WPS Office (International)
                "org.xmind.cathy.application", // XMind
                "com.yuque.app", // Yuque
                "com.zettlr.app", // Zettlr
            ],
            .coding: [
                "org.alacritty", // Alacritty
                "com.google.android.studio", // Android Studio
                "me.qii404.another-redis-desktop-manager", // Another Redis Desktop Manager
                "cn.apifox.app", // Apifox
                "cc.arduino.IDE2", // Arduino IDE
                "com.torusknot.SourceTreeNotMAS", // Atlassian SourceTree
                "com.barebones.bbedit", // BBEdit
                "io.beekeeperstudio.desktop", // Beekeeper Studio
                "com.ScooterSoftware.BeyondCompare", // Beyond Compare
                "com.usebruno.app", // Bruno
                "com.xk72.Charles", // Charles
                "com.jetbrains.CLion", // CLion
                "com.cmuxterm.app", // cmux
                "com.kodeora.lumen", // Code AI Coding Assistant
                "app.codeedit.CodeEdit", // CodeEdit
                "com.coteditor.CotEditor", // CotEditor
                "com.jetbrains.datagrip", // DataGrip
                "net.sourceforge.sqlitebrowser", // DB Browser for SQLite
                "org.jkiss.dbeaver.core.product", // DBeaver Community Edition
                "com.dbx.app", // DBX
                "com.exafunction.windsurf", // Devin Desktop
                "org.electerm.electerm", // electerm
                "org.gnu.Emacs", // Emacs
                "com.DanPristupov.Fork", // Fork
                "com.mitchellh.ghostty", // Ghostty
                "com.gitbutler.app", // GitButler
                "com.github.GitHubClient", // GitHub Desktop
                "com.axosoft.gitkraken", // GitKraken
                "org.godotengine.godot", // Godot Engine
                "com.jetbrains.goland", // GoLand
                "com.google.antigravity-ide", // Google Antigravity IDE
                "app.liten.Gram", // Gram
                "com.todesktop.230313mzl4w4u92", // Grok Build (formerly Cursor)
                "com.ridiculousfish.HexFiend", // Hex Fiend
                "io.hoppscotch.desktop", // Hoppscotch
                "tech.httptoolkit.desktop", // HTTP Toolkit
                "com.insomnia.app", // Insomnia
                "com.jetbrains.intellij", // IntelliJ IDEA Ultimate
                "com.googlecode.iterm2", // iTerm2
                "com.jetbrains.air", // JetBrains Air
                "com.jetbrains.PhpStorm", // JetBrains PhpStorm
                "com.jetbrains.rider", // JetBrains Rider
                "com.electron.jupyterlab-desktop", // JupyterLab App
                "org.kde.kate", // Kate
                "org.kde.KDiff3", // KDiff3
                "dev.kiro.desktop", // Kiro
                "net.kovidgoyal.kitty", // kitty
                "com.github.variar.klogg", // Klogg
                "com.electron.kontena-lens", // Lens
                "org.vim.MacVim", // MacVim
                "org.gnome.Meld", // Meld for macOS
                "com.microsoft.VSCode", // Microsoft Visual Studio Code
                "com.microsoft.VSCodeInsiders", // Microsoft Visual Studio Code Insiders
                "com.mockoon.app", // Mockoon
                "com.mongodb.compass", // MongoDB Compass
                "de.t7n.apps.mqtt-explorer", // MQTT Explorer
                "de.rnd7.MQTTAnalyzer", // MQTTAnalyzer
                "com.electron.mqttx", // MQTTX
                "com.oracle.workbench.MySQLWorkbench", // MySQL Workbench
                "com.neovide.neovide", // Neovide
                "org.pgadmin.pgadmin4", // pgAdmin4
                "at.eggerapps.Postico", // Postico
                "com.postmanlabs.mac", // Postman
                "com.proxyman.NSProxy", // Proxyman
                "com.jetbrains.pycharm", // PyCharm
                "org.qt-project.qtcreator", // Qt Creator
                "com.rabiapi.RabiAPI", // RabiAPI / Gotcha
                "com.reactotron.app", // Reactotron
                "com.reqable.macosx", // Reqable
                "com.raphaelamorim.rio", // Rio
                "com.rstudio.desktop", // RStudio
                "com.apple.ScriptEditor2", // Script Editor
                "com.sequel-ace.sequel-ace", // Sequel Ace
                "cn.sonwa.SerialPort-Pro", // SerialPort Pro
                "com.sourcegit.app", // SourceGit
                "com.sublimemerge", // Sublime Merge
                "com.sublimetext.4", // Sublime Text
                "app.supabit.supacode", // supacode
                "org.tabby", // Tabby
                "com.tinyapp.TablePlus", // TablePlus
                "com.TablePro", // TablePro
                "com.apple.Terminal", // Terminal
                "com.termius-dmg.mac", // Termius
                "com.macromates.TextMate", // TextMate
                "org.thonny.Thonny", // Thonny
                "com.trae.app", // Trae
                "com.unity3d.UnityEditor5.x", // Unity Editor
                "com.unity3d.unityhub", // Unity Hub
                "com.vscodium", // VSCodium
                "dev.warp.Warp-Stable", // Warp
                "dev.warp.Warp-Preview", // Warp Preview
                "dev.commandline.waveterm", // Wave Terminal
                "com.jetbrains.WebStorm", // WebStorm
                "com.tencent.wechat.devtools", // Wechat DevTools
                "com.github.wez.wezterm", // WezTerm
                "org.wireshark.Wireshark", // Wireshark
                "com.apple.dt.Xcode", // Xcode
                "app.yaak.desktop", // Yaak
                "dev.zcode.app", // ZCode
                "dev.zed.Zed", // Zed
            ],
            .everyday: [
                "com.1password.1password", // 1Password
                "com.canva.affinity", // Affinity
                "com.runningwithcrayons.Alfred", // Alfred
                "com.philandro.anydesk", // AnyDesk
                "com.apple.AppStore", // App Store
                "company.thebrowser.Browser", // Arc
                "org.audacityteam.audacity", // Audacity 3
                "org.audacityteam.audacity4", // Audacity 4
                "com.bambulab.bambu-studio", // Bambu Studio
                "com.surteesstudios.Bartender", // Bartender
                "pro.betterdisplay.BetterDisplay", // BetterDisplay
                "com.hegenberg.BetterTouchTool", // BetterTouchTool
                "com.bitwarden.desktop", // Bitwarden
                "org.blenderfoundation.blender", // Blender
                "com.brave.Browser", // Brave
                "com.apple.iCal", // Calendar
                "com.lemon.lvoverseas", // CapCut
                "com.openai.atlas", // ChatGPT Atlas
                "org.chromium.Chromium", // Chromium
                "pl.maketheweb.cleanshotx", // CleanShot
                "ai.perplexity.comet", // Comet
                "com.apple.AddressBook", // Contacts
                "com.codeweavers.CrossOver", // CrossOver
                "ch.sudo.cyberduck", // Cyberduck
                "com.blackmagic-design.DaVinciResolveLite", // DaVinci Resolve
                "com.blackmagic-design.DaVinciResolveAppStore", // DaVinci Resolve Studio
                "com.docker.docker", // Docker Desktop
                "com.getdropbox.dropbox", // Dropbox
                "com.duckduckgo.macos.browser", // DuckDuckGo
                "com.figma.Desktop", // Figma
                "com.apple.FinalCut", // Final Cut Pro
                "com.apple.FinalCutApp", // Final Cut Pro (Apple Creator Studio)
                "com.apple.finder", // Finder
                "org.mozilla.firefoxdeveloperedition", // Firefox Developer Edition
                "com.freecad.FreeCAD", // FreeCAD
                "net.freemacsoft.AppCleaner", // FreeMacSoft AppCleaner
                "org.gimp.gimp-3.2", // GIMP
                "com.google.Chrome", // Google Chrome
                "com.google.drivefs", // Google Drive
                "org.hammerspoon.Hammerspoon", // Hammerspoon
                "fr.handbrake.HandBrake", // HandBrake
                "com.jordanbaird.Ice", // Ice
                "com.colliderli.iina", // IINA
                "com.apple.iMovieApp", // iMovie
                "org.inkscape.Inkscape", // Inkscape
                "com.mowglii.ItsycalApp", // Itsycal
                "org.pqrs.Karabiner-Elements.Settings", // Karabiner Elements
                "com.aone.keka", // Keka
                "org.krita", // Krita
                "io.gitlab.librewolf-community.librewolf", // LibreWolf
                "com.linear", // Linear
                "org.localsend.localsendApp", // LocalSend
                "com.MrKai77.Loop", // Loop
                "org.p0deje.Maccy", // Maccy
                "com.apple.Maps", // Maps
                "com.microsoft.edgemac", // Microsoft Edge
                "org.mozilla.firefox", // Mozilla Firefox
                "net.mullvad.vpn", // Mullvad VPN
                "com.apple.Music", // Music
                "com.nextcloud.desktopclient", // Nextcloud
                "com.nordvpn.macos", // NordVPN
                "com.cron.electron", // Notion Calendar
                "com.obsproject.obs-studio", // OBS
                "com.microsoft.OneDrive", // OneDrive
                "com.microsoft.OneDrive-mac", // OneDrive (Mac App Store)
                "com.operasoftware.Opera", // Opera
                "dev.kdrag0n.MacVirt", // OrbStack
                "com.softfever3d.orca-slicer", // Orca Slicer
                "com.kagi.kagimacOS", // Orion Browser
                "com.apple.Photos", // Photos
                "com.pixelmatorteam.pixelmator.x", // Pixelmator Pro
                "com.apple.pixelmator", // Pixelmator Pro (Apple Creator Studio)
                "io.podmandesktop.PodmanDesktop", // Podman Desktop
                "com.apple.Preview", // Preview
                "com.apple.QuickTimePlayerX", // QuickTime Player
                "io.rancherdesktop.app", // Rancher Desktop
                "com.raycast.macos", // Raycast
                "com.knollsoft.Rectangle", // Rectangle
                "com.apple.reminders", // Reminders
                "com.apple.Safari", // Safari
                "cc.ffitch.shottr", // Shottr
                "com.spotify.client", // Spotify
                "eu.exelban.Stats", // Stats
                "com.valvesoftware.steam", // Steam
                "com.github.xor-gate.syncthing-macosx", // Syncthing
                "com.apple.systempreferences", // System Settings
                "io.tailscale.ipn.macos", // Tailscale
                "io.tailscale.ipn.macsys", // Tailscale
                "com.teamviewer.TeamViewer", // TeamViewer
                "cx.c3.theunarchiver", // The Unarchiver
                "com.culturedcode.ThingsMac", // Things 3
                "com.todoist.mac.Todoist", // Todoist
                "org.torproject.torbrowser", // Tor Browser
                "net.tunnelblick.tunnelblick", // Tunnelblick
                "com.utmapp.UTM", // UTM
                "com.vivaldi.Vivaldi", // Vivaldi
                "org.videolan.vlc", // VLC media player
                "com.isaacmarovitz.Whisky", // Whisky
                "com.microsoft.rdc.macos", // Windows App
                "com.wireguard.macos", // WireGuard
            ],
        ]

        return Dictionary(uniqueKeysWithValues: bundleIdentifiers.flatMap { profile, identifiers in
            identifiers.map { ($0.lowercased(), profile) }
        })
    }()
}
