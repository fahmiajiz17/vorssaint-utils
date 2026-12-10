// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

struct SystemSoundFollowStrings {
    let title: String
    let caption: String
}

extension FeatureStrings {
    static func systemSoundFollow(_ language: AppLanguage) -> SystemSoundFollowStrings {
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

extension SystemSoundFollowStrings {
    static let enUS = SystemSoundFollowStrings(
        title: "System sounds follow the shortcut",
        caption: "Alerts and sound effects move to the new output too, as when choosing an output in macOS. Outputs picked in the volume mixer stay separate."
    )

    static let ptBR = SystemSoundFollowStrings(
        title: "Sons do sistema acompanham o atalho",
        caption: "Alertas e efeitos sonoros também vão para a nova saída, como ao escolher uma saída no macOS. Saídas escolhidas no mixer de volume continuam separadas."
    )

    static let tr = SystemSoundFollowStrings(
        title: "Sistem sesleri kısayolu izler",
        caption: "Uyarılar ve ses efektleri de macOS içinde çıkış seçildiğindeki gibi yeni çıkışa geçer. Ses mikserinde seçilen çıkışlar ayrı kalır."
    )

    static let ru = SystemSoundFollowStrings(
        title: "Системные звуки следуют за сочетанием",
        caption: "Предупреждения и звуковые эффекты тоже переходят на новый выход, как при выборе выхода в macOS. Выходы, выбранные в микшере громкости, остаются раздельными."
    )

    static let es = SystemSoundFollowStrings(
        title: "Los sonidos del sistema siguen al atajo",
        caption: "Las alertas y los efectos de sonido también pasan a la nueva salida, como al elegir una salida en macOS. Las salidas elegidas en el mezclador de volumen siguen separadas."
    )

    static let sk = SystemSoundFollowStrings(
        title: "Systémové zvuky nasledujú skratku",
        caption: "Upozornenia a zvukové efekty sa tiež presunú na nový výstup, ako pri výbere výstupu v macOS. Výstupy zvolené v mixéri hlasitosti zostanú oddelené."
    )

    static let de = SystemSoundFollowStrings(
        title: "Systemtöne folgen dem Kurzbefehl",
        caption: "Hinweise und Toneffekte wechseln ebenfalls zum neuen Ausgang, wie bei der Ausgangswahl in macOS. Im Lautstärkemixer gewählte Ausgänge bleiben getrennt."
    )

    static let fr = SystemSoundFollowStrings(
        title: "Les sons système suivent le raccourci",
        caption: "Les alertes et les effets sonores passent aussi sur la nouvelle sortie, comme lors du choix d’une sortie dans macOS. Les sorties choisies dans le mixeur de volume restent séparées."
    )

    static let it = SystemSoundFollowStrings(
        title: "I suoni di sistema seguono la scorciatoia",
        caption: "Anche avvisi ed effetti sonori passano alla nuova uscita, come quando si sceglie un’uscita in macOS. Le uscite scelte nel mixer del volume restano separate."
    )

    static let ja = SystemSoundFollowStrings(
        title: "システムサウンドもショートカットに合わせる",
        caption: "macOSで出力を選んだときと同じように、通知音とサウンドエフェクトも新しい出力に切り替わります。音量ミキサーで選んだ出力は別々のままです。"
    )

    static let ko = SystemSoundFollowStrings(
        title: "시스템 사운드도 단축키를 따라감",
        caption: "macOS에서 출력을 선택할 때처럼 알림음과 사운드 효과도 새 출력으로 이동합니다. 볼륨 믹서에서 고른 출력은 따로 유지됩니다."
    )

    static let zhHans = SystemSoundFollowStrings(
        title: "系统声音跟随快捷键",
        caption: "提示音和声音效果也会切换到新的输出，就像在 macOS 中选择输出一样。在音量混音器中选择的输出保持独立。"
    )

    static let zhTW = SystemSoundFollowStrings(
        title: "系統聲音跟隨快速鍵",
        caption: "提示聲和音效也會切換到新的輸出，就像在 macOS 中選擇輸出一樣。在音量混音器中選擇的輸出會保持分開。"
    )

    static let zhHK = SystemSoundFollowStrings(
        title: "系統聲音跟隨快速鍵",
        caption: "提示聲和音效亦會切換到新的輸出，就像在 macOS 中選擇輸出一樣。在音量混音器中選擇的輸出會保持分開。"
    )

    static let uk = SystemSoundFollowStrings(
        title: "Системні звуки слідують за скороченням",
        caption: "Сповіщення та звукові ефекти теж переходять на новий вихід, як під час вибору виходу в macOS. Виходи, вибрані в мікшері гучності, залишаються окремими."
    )
}
