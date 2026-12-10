// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

struct OutputSwitcherStrings {
    let systemSoundsTitle: String
    let systemSoundsCaption: String
    let islandActivity: String
    let islandTitle: String
}

extension FeatureStrings {
    static func outputSwitcher(_ language: AppLanguage) -> OutputSwitcherStrings {
        switch language {
        case .enUS: return .enUS
        case .ptBR: return .ptBR
        case .tr: return .tr
        case .ru: return .ru
        case .es: return .es
        case .sk: return .sk
        case .de: return .de
        case .fr: return .fr
        case .it: return .it
        case .ja: return .ja
        case .ko: return .ko
        case .zhHans: return .zhHans
        case .zhTW: return .zhTW
        case .zhHK: return .zhHK
        case .uk: return .uk
        }
    }
}

extension OutputSwitcherStrings {
    static let enUS = OutputSwitcherStrings(
        systemSoundsTitle: "System sounds follow the shortcut",
        systemSoundsCaption: "Alerts and sound effects move to the new output too, as when choosing an output in macOS. Outputs picked in the volume mixer stay separate.",
        islandActivity: "Output switch",
        islandTitle: "Output"
    )

    static let ptBR = OutputSwitcherStrings(
        systemSoundsTitle: "Sons do sistema acompanham o atalho",
        systemSoundsCaption: "Alertas e efeitos sonoros também vão para a nova saída, como ao escolher uma saída no macOS. Saídas escolhidas no mixer de volume continuam separadas.",
        islandActivity: "Troca de saída",
        islandTitle: "Saída"
    )

    static let tr = OutputSwitcherStrings(
        systemSoundsTitle: "Sistem sesleri kısayolu izler",
        systemSoundsCaption: "Uyarılar ve ses efektleri de macOS içinde çıkış seçildiğindeki gibi yeni çıkışa geçer. Ses mikserinde seçilen çıkışlar ayrı kalır.",
        islandActivity: "Çıkış değişimi",
        islandTitle: "Çıkış"
    )

    static let ru = OutputSwitcherStrings(
        systemSoundsTitle: "Системные звуки следуют за сочетанием",
        systemSoundsCaption: "Предупреждения и звуковые эффекты тоже переходят на новый выход, как при выборе выхода в macOS. Выходы, выбранные в микшере громкости, остаются раздельными.",
        islandActivity: "Смена выхода",
        islandTitle: "Выход"
    )

    static let es = OutputSwitcherStrings(
        systemSoundsTitle: "Los sonidos del sistema siguen al atajo",
        systemSoundsCaption: "Las alertas y los efectos de sonido también pasan a la nueva salida, como al elegir una salida en macOS. Las salidas elegidas en el mezclador de volumen siguen separadas.",
        islandActivity: "Cambio de salida",
        islandTitle: "Salida"
    )

    static let sk = OutputSwitcherStrings(
        systemSoundsTitle: "Systémové zvuky nasledujú skratku",
        systemSoundsCaption: "Upozornenia a zvukové efekty sa tiež presunú na nový výstup, ako pri výbere výstupu v macOS. Výstupy zvolené v mixéri hlasitosti zostanú oddelené.",
        islandActivity: "Prepnutie výstupu",
        islandTitle: "Výstup"
    )

    static let de = OutputSwitcherStrings(
        systemSoundsTitle: "Systemtöne folgen dem Kurzbefehl",
        systemSoundsCaption: "Hinweise und Toneffekte wechseln ebenfalls zum neuen Ausgang, wie bei der Ausgangswahl in macOS. Im Lautstärkemixer gewählte Ausgänge bleiben getrennt.",
        islandActivity: "Ausgangswechsel",
        islandTitle: "Ausgang"
    )

    static let fr = OutputSwitcherStrings(
        systemSoundsTitle: "Les sons système suivent le raccourci",
        systemSoundsCaption: "Les alertes et les effets sonores passent aussi sur la nouvelle sortie, comme lors du choix d’une sortie dans macOS. Les sorties choisies dans le mixeur de volume restent séparées.",
        islandActivity: "Changement de sortie",
        islandTitle: "Sortie"
    )

    static let it = OutputSwitcherStrings(
        systemSoundsTitle: "I suoni di sistema seguono la scorciatoia",
        systemSoundsCaption: "Anche avvisi ed effetti sonori passano alla nuova uscita, come quando si sceglie un’uscita in macOS. Le uscite scelte nel mixer del volume restano separate.",
        islandActivity: "Cambio uscita",
        islandTitle: "Uscita"
    )

    static let ja = OutputSwitcherStrings(
        systemSoundsTitle: "システムサウンドもショートカットに合わせる",
        systemSoundsCaption: "macOSで出力を選んだときと同じように、通知音とサウンドエフェクトも新しい出力に切り替わります。音量ミキサーで選んだ出力は別々のままです。",
        islandActivity: "出力の切り替え",
        islandTitle: "出力"
    )

    static let ko = OutputSwitcherStrings(
        systemSoundsTitle: "시스템 사운드도 단축키를 따라감",
        systemSoundsCaption: "macOS에서 출력을 선택할 때처럼 알림음과 사운드 효과도 새 출력으로 이동합니다. 볼륨 믹서에서 고른 출력은 따로 유지됩니다.",
        islandActivity: "출력 전환",
        islandTitle: "출력"
    )

    static let zhHans = OutputSwitcherStrings(
        systemSoundsTitle: "系统声音跟随快捷键",
        systemSoundsCaption: "提示音和声音效果也会切换到新的输出，就像在 macOS 中选择输出一样。在音量混音器中选择的输出保持独立。",
        islandActivity: "输出切换",
        islandTitle: "输出"
    )

    static let zhTW = OutputSwitcherStrings(
        systemSoundsTitle: "系統聲音跟隨快速鍵",
        systemSoundsCaption: "提示聲和音效也會切換到新的輸出，就像在 macOS 中選擇輸出一樣。在音量混音器中選擇的輸出會保持分開。",
        islandActivity: "輸出切換",
        islandTitle: "輸出"
    )

    static let zhHK = OutputSwitcherStrings(
        systemSoundsTitle: "系統聲音跟隨快速鍵",
        systemSoundsCaption: "提示聲和音效亦會切換到新的輸出，就像在 macOS 中選擇輸出一樣。在音量混音器中選擇的輸出會保持分開。",
        islandActivity: "輸出切換",
        islandTitle: "輸出"
    )

    static let uk = OutputSwitcherStrings(
        systemSoundsTitle: "Системні звуки слідують за скороченням",
        systemSoundsCaption: "Сповіщення та звукові ефекти теж переходять на новий вихід, як під час вибору виходу в macOS. Виходи, вибрані в мікшері гучності, залишаються окремими.",
        islandActivity: "Зміна виходу",
        islandTitle: "Вихід"
    )
}
