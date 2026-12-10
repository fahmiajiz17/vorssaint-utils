// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

struct ExternalMonitorStrings {
    let softwareVolumeTitle: String
    let softwareVolumeCaption: String
    let softwareVolumeKeys: String
    let softwareVolumeActiveFormat: String
    let softwareVolumePermission: String
    let softwareVolumeUnavailable: String
    let softwareVolumeKeysNeedAccess: String
    let softwareVolumeHelp: String
    let softwareVolumePausedFormat: String
    let autoOffTitle: String
    let autoOffCaption: String

    func softwareVolumeActive(_ output: String) -> String {
        String(format: softwareVolumeActiveFormat, output)
    }

    func softwareVolumePaused(_ app: String) -> String {
        String(format: softwareVolumePausedFormat, app, app)
    }
}

extension FeatureStrings {
    static func externalMonitor(_ language: AppLanguage) -> ExternalMonitorStrings {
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

extension ExternalMonitorStrings {
    static let enUS = ExternalMonitorStrings(
        softwareVolumeTitle: "Volume for outputs without volume control",
        softwareVolumeCaption: "Monitors and TVs on HDMI or DisplayPort, and other outputs macOS cannot turn down, follow the volume slider, the Dynamic Island and the volume keys. Vorssaint lowers the sound before it reaches the output and leaves it untouched at full volume.",
        softwareVolumeKeys: "Volume keys control it",
        softwareVolumeActiveFormat: "Controlling %@",
        softwareVolumePermission: "Allow System Audio Recording for Vorssaint so it can lower the sound.",
        softwareVolumeUnavailable: "This output stopped taking the volume, so it plays at full level. Switch outputs or move the slider to try again.",
        softwareVolumeKeysNeedAccess: "The volume keys need Accessibility access.",
        softwareVolumeHelp: "Lowered by Vorssaint. The monitor’s own volume stays where it is.",
        softwareVolumePausedFormat: "Paused while %@ is running: both would process the same sound and play it twice. Quit %@ to use this.",
        autoOffTitle: "Turn off the built-in display with an external one",
        autoOffCaption: "Switches the Mac’s own screen off while an external display is in use, including after a restart or wake. It comes back when the external display goes away. Turning it on by hand keeps it on until the displays change."
    )

    static let ptBR = ExternalMonitorStrings(
        softwareVolumeTitle: "Volume para saídas sem controle de volume",
        softwareVolumeCaption: "Monitores e TVs em HDMI ou DisplayPort, e outras saídas que o macOS não consegue abaixar, seguem o controle de volume, a Dynamic Island e as teclas de volume. O Vorssaint reduz o som antes de chegar à saída e não mexe nele no volume máximo.",
        softwareVolumeKeys: "As teclas de volume o controlam",
        softwareVolumeActiveFormat: "Controlando %@",
        softwareVolumePermission: "Permita a Gravação de Áudio do Sistema para o Vorssaint poder reduzir o som.",
        softwareVolumeUnavailable: "Esta saída deixou de aceitar o volume e toca no nível máximo. Troque de saída ou mova o controle para tentar de novo.",
        softwareVolumeKeysNeedAccess: "As teclas de volume precisam de acesso de Acessibilidade.",
        softwareVolumeHelp: "Reduzido pelo Vorssaint. O volume do próprio monitor não muda.",
        softwareVolumePausedFormat: "Pausado enquanto %@ estiver aberto: os dois processariam o mesmo som e o tocariam duas vezes. Encerre %@ para usar isto.",
        autoOffTitle: "Desligar a tela integrada com uma externa",
        autoOffCaption: "Desliga a tela do Mac enquanto uma tela externa estiver em uso, inclusive após reiniciar ou despertar. Ela volta quando a tela externa sai. Ligá-la manualmente a mantém ligada até as telas mudarem."
    )

    static let tr = ExternalMonitorStrings(
        softwareVolumeTitle: "Ses denetimi olmayan çıkışlar için ses düzeyi",
        softwareVolumeCaption: "HDMI veya DisplayPort üzerindeki monitörler ve TV’ler ile macOS’in kısamadığı diğer çıkışlar ses kaydırıcısını, Dynamic Island’ı ve ses tuşlarını izler. Vorssaint sesi çıkışa ulaşmadan kısar ve tam ses düzeyinde sese dokunmaz.",
        softwareVolumeKeys: "Ses tuşları bunu denetler",
        softwareVolumeActiveFormat: "%@ denetleniyor",
        softwareVolumePermission: "Sesi kısabilmesi için Vorssaint’e Sistem Sesi Kaydı izni verin.",
        softwareVolumeUnavailable: "Bu çıkış ses düzeyini almayı bıraktı, bu yüzden tam düzeyde çalıyor. Yeniden denemek için çıkışı değiştirin veya kaydırıcıyı oynatın.",
        softwareVolumeKeysNeedAccess: "Ses tuşları için Erişilebilirlik izni gerekir.",
        softwareVolumeHelp: "Vorssaint tarafından kısıldı. Monitörün kendi ses düzeyi değişmez.",
        softwareVolumePausedFormat: "%@ çalışırken duraklatıldı: ikisi aynı sesi işleyip iki kez çalar. Bunu kullanmak için %@ uygulamasından çıkın.",
        autoOffTitle: "Harici ekranla dahili ekranı kapat",
        autoOffCaption: "Harici bir ekran kullanılırken, yeniden başlatma veya uyanma sonrasında da Mac’in kendi ekranını kapatır. Harici ekran ayrılınca geri gelir. Elle açarsanız ekranlar değişene kadar açık kalır."
    )

    static let ru = ExternalMonitorStrings(
        softwareVolumeTitle: "Громкость для выходов без регулировки",
        softwareVolumeCaption: "Мониторы и телевизоры по HDMI или DisplayPort и другие выходы, громкость которых macOS не меняет, слушаются ползунка, Dynamic Island и клавиш громкости. Vorssaint приглушает звук до выхода и не трогает его на полной громкости.",
        softwareVolumeKeys: "Клавиши громкости управляют им",
        softwareVolumeActiveFormat: "Управление: %@",
        softwareVolumePermission: "Разрешите Vorssaint запись системного звука, чтобы он мог приглушать звук.",
        softwareVolumeUnavailable: "Этот выход перестал принимать громкость и играет на полной. Смените выход или подвигайте ползунок, чтобы повторить.",
        softwareVolumeKeysNeedAccess: "Клавишам громкости нужен доступ к универсальному доступу.",
        softwareVolumeHelp: "Приглушено Vorssaint. Собственная громкость монитора не меняется.",
        softwareVolumePausedFormat: "Приостановлено, пока работает %@: оба обрабатывали бы один и тот же звук и воспроизводили его дважды. Закройте %@, чтобы пользоваться этим.",
        autoOffTitle: "Выключать встроенный дисплей при внешнем",
        autoOffCaption: "Выключает экран Mac, пока используется внешний дисплей, в том числе после перезагрузки или пробуждения. Экран возвращается, когда внешний дисплей отключается. Если включить его вручную, он останется включённым до смены дисплеев."
    )

    static let es = ExternalMonitorStrings(
        softwareVolumeTitle: "Volumen para salidas sin control de volumen",
        softwareVolumeCaption: "Los monitores y televisores por HDMI o DisplayPort, y otras salidas que macOS no puede bajar, siguen el control de volumen, la Dynamic Island y las teclas de volumen. Vorssaint baja el sonido antes de que llegue a la salida y no lo toca con el volumen al máximo.",
        softwareVolumeKeys: "Las teclas de volumen lo controlan",
        softwareVolumeActiveFormat: "Controlando %@",
        softwareVolumePermission: "Permite la Grabación de audio del sistema a Vorssaint para que pueda bajar el sonido.",
        softwareVolumeUnavailable: "Esta salida dejó de aceptar el volumen y suena al máximo. Cambia de salida o mueve el control para intentarlo de nuevo.",
        softwareVolumeKeysNeedAccess: "Las teclas de volumen necesitan acceso de Accesibilidad.",
        softwareVolumeHelp: "Bajado por Vorssaint. El volumen propio del monitor no cambia.",
        softwareVolumePausedFormat: "En pausa mientras %@ está abierto: ambos procesarían el mismo sonido y lo reproducirían dos veces. Cierra %@ para usar esto.",
        autoOffTitle: "Apagar la pantalla integrada con una externa",
        autoOffCaption: "Apaga la pantalla del Mac mientras se usa una pantalla externa, también tras reiniciar o despertar. Vuelve cuando la pantalla externa se va. Si la enciendes a mano, sigue encendida hasta que cambien las pantallas."
    )

    static let sk = ExternalMonitorStrings(
        softwareVolumeTitle: "Hlasitosť pre výstupy bez ovládania hlasitosti",
        softwareVolumeCaption: "Monitory a televízory cez HDMI alebo DisplayPort a ďalšie výstupy, ktoré macOS nevie stlmiť, sa riadia posuvníkom hlasitosti, Dynamic Island a klávesmi hlasitosti. Vorssaint stlmí zvuk skôr, než dorazí na výstup, a pri plnej hlasitosti sa ho nedotkne.",
        softwareVolumeKeys: "Klávesy hlasitosti ho ovládajú",
        softwareVolumeActiveFormat: "Ovláda sa %@",
        softwareVolumePermission: "Povoľte Vorssaintu nahrávanie systémového zvuku, aby mohol stlmiť zvuk.",
        softwareVolumeUnavailable: "Tento výstup prestal prijímať hlasitosť, preto hrá naplno. Prepnite výstup alebo pohnite posuvníkom a skúste to znova.",
        softwareVolumeKeysNeedAccess: "Klávesy hlasitosti potrebujú prístup k Prístupnosti.",
        softwareVolumeHelp: "Stlmené Vorssaintom. Vlastná hlasitosť monitora sa nemení.",
        softwareVolumePausedFormat: "Pozastavené, kým beží %@: obe by spracovali ten istý zvuk a prehrali ho dvakrát. Ukončite %@, ak to chcete používať.",
        autoOffTitle: "Vypnúť vstavaný displej pri externom",
        autoOffCaption: "Vypne obrazovku Macu, kým sa používa externý displej, aj po reštarte alebo prebudení. Vráti sa, keď externý displej zmizne. Ak ju zapnete ručne, ostane zapnutá, kým sa displeje nezmenia."
    )

    static let de = ExternalMonitorStrings(
        softwareVolumeTitle: "Lautstärke für Ausgänge ohne Lautstärkeregelung",
        softwareVolumeCaption: "Monitore und Fernseher an HDMI oder DisplayPort sowie andere Ausgänge, die macOS nicht leiser stellen kann, folgen dem Lautstärkeregler, der Dynamic Island und den Lautstärketasten. Vorssaint senkt den Ton, bevor er den Ausgang erreicht, und lässt ihn bei voller Lautstärke unberührt.",
        softwareVolumeKeys: "Lautstärketasten steuern sie",
        softwareVolumeActiveFormat: "Steuert %@",
        softwareVolumePermission: "Erlaube Vorssaint die Systemaudioaufnahme, damit es den Ton senken kann.",
        softwareVolumeUnavailable: "Dieser Ausgang nimmt die Lautstärke nicht mehr an und spielt mit voller Lautstärke. Wechsle den Ausgang oder bewege den Regler für einen neuen Versuch.",
        softwareVolumeKeysNeedAccess: "Die Lautstärketasten brauchen Zugriff auf Bedienungshilfen.",
        softwareVolumeHelp: "Von Vorssaint gesenkt. Die eigene Lautstärke des Monitors bleibt unverändert.",
        softwareVolumePausedFormat: "Pausiert, solange %@ läuft: Beide würden denselben Ton verarbeiten und doppelt abspielen. Beende %@, um dies zu nutzen.",
        autoOffTitle: "Eingebautes Display bei externem ausschalten",
        autoOffCaption: "Schaltet den Bildschirm des Mac aus, solange ein externes Display genutzt wird, auch nach Neustart oder Ruhezustand. Er kommt zurück, wenn das externe Display wegfällt. Von Hand eingeschaltet bleibt er an, bis sich die Displays ändern."
    )

    static let fr = ExternalMonitorStrings(
        softwareVolumeTitle: "Volume des sorties sans réglage de volume",
        softwareVolumeCaption: "Les moniteurs et téléviseurs en HDMI ou DisplayPort, et les autres sorties que macOS ne peut pas baisser, suivent le curseur de volume, la Dynamic Island et les touches de volume. Vorssaint baisse le son avant qu’il n’atteigne la sortie et n’y touche pas à plein volume.",
        softwareVolumeKeys: "Les touches de volume le règlent",
        softwareVolumeActiveFormat: "Contrôle de %@",
        softwareVolumePermission: "Autorisez l’enregistrement audio du système pour Vorssaint afin qu’il puisse baisser le son.",
        softwareVolumeUnavailable: "Cette sortie n’accepte plus le volume et joue à plein niveau. Changez de sortie ou bougez le curseur pour réessayer.",
        softwareVolumeKeysNeedAccess: "Les touches de volume nécessitent l’accès Accessibilité.",
        softwareVolumeHelp: "Baissé par Vorssaint. Le volume propre du moniteur ne change pas.",
        softwareVolumePausedFormat: "En pause tant que %@ est ouvert\u{00A0}: les deux traiteraient le même son et le joueraient deux fois. Quittez %@ pour utiliser ceci.",
        autoOffTitle: "Éteindre l’écran intégré avec un écran externe",
        autoOffCaption: "Éteint l’écran du Mac tant qu’un écran externe est utilisé, y compris après un redémarrage ou une sortie de veille. Il revient quand l’écran externe disparaît. Rallumé à la main, il reste allumé jusqu’au prochain changement d’écrans."
    )

    static let it = ExternalMonitorStrings(
        softwareVolumeTitle: "Volume per uscite senza controllo del volume",
        softwareVolumeCaption: "Monitor e TV su HDMI o DisplayPort, e altre uscite che macOS non riesce ad abbassare, seguono il cursore del volume, la Dynamic Island e i tasti del volume. Vorssaint abbassa il suono prima che arrivi all’uscita e non lo tocca al volume massimo.",
        softwareVolumeKeys: "I tasti del volume lo regolano",
        softwareVolumeActiveFormat: "Controllo di %@",
        softwareVolumePermission: "Consenti a Vorssaint la registrazione dell’audio di sistema per poter abbassare il suono.",
        softwareVolumeUnavailable: "Questa uscita non accetta più il volume e suona al massimo. Cambia uscita o muovi il cursore per riprovare.",
        softwareVolumeKeysNeedAccess: "I tasti del volume richiedono l’accesso ad Accessibilità.",
        softwareVolumeHelp: "Abbassato da Vorssaint. Il volume del monitor resta invariato.",
        softwareVolumePausedFormat: "In pausa mentre %@ è aperto: entrambi elaborerebbero lo stesso suono riproducendolo due volte. Esci da %@ per usarlo.",
        autoOffTitle: "Spegni lo schermo integrato con uno esterno",
        autoOffCaption: "Spegne lo schermo del Mac mentre è in uso uno schermo esterno, anche dopo un riavvio o il risveglio. Torna quando lo schermo esterno viene scollegato. Se lo riaccendi a mano, resta acceso finché gli schermi non cambiano."
    )

    static let ja = ExternalMonitorStrings(
        softwareVolumeTitle: "音量を調整できない出力の音量",
        softwareVolumeCaption: "HDMI や DisplayPort のモニタやテレビなど、macOS が音量を下げられない出力も、音量スライダ、Dynamic Island、音量キーで調整できます。Vorssaint が出力に届く前に音を下げ、最大音量のときは音に手を加えません。",
        softwareVolumeKeys: "音量キーで調整する",
        softwareVolumeActiveFormat: "%@ を調整中",
        softwareVolumePermission: "音を下げるには Vorssaint にシステムオーディオ録音を許可してください。",
        softwareVolumeUnavailable: "この出力が音量を受け付けなくなったため、最大音量で再生しています。出力を切り替えるかスライダを動かして再試行してください。",
        softwareVolumeKeysNeedAccess: "音量キーにはアクセシビリティの許可が必要です。",
        softwareVolumeHelp: "Vorssaint が下げています。モニタ本体の音量は変わりません。",
        softwareVolumePausedFormat: "%@ の実行中は一時停止します。両方が同じ音を処理して二重に再生してしまうためです。使うには %@ を終了してください。",
        autoOffTitle: "外部ディスプレイ使用中は内蔵ディスプレイをオフ",
        autoOffCaption: "外部ディスプレイを使っている間は、再起動やスリープ解除の後も Mac の画面をオフにします。外部ディスプレイを外すと戻ります。手動でオンにすると、ディスプレイ構成が変わるまでオンのままです。"
    )

    static let ko = ExternalMonitorStrings(
        softwareVolumeTitle: "음량 조절이 없는 출력의 음량",
        softwareVolumeCaption: "HDMI나 DisplayPort로 연결한 모니터와 TV 등 macOS가 음량을 낮출 수 없는 출력도 음량 슬라이더, Dynamic Island, 음량 키를 따릅니다. Vorssaint가 출력에 도달하기 전에 소리를 낮추며, 최대 음량에서는 소리를 건드리지 않습니다.",
        softwareVolumeKeys: "음량 키로 조절",
        softwareVolumeActiveFormat: "%@ 조절 중",
        softwareVolumePermission: "소리를 낮추려면 Vorssaint에 시스템 오디오 녹음을 허용하세요.",
        softwareVolumeUnavailable: "이 출력이 음량을 더 이상 받지 않아 최대 음량으로 재생됩니다. 출력을 바꾸거나 슬라이더를 움직여 다시 시도하세요.",
        softwareVolumeKeysNeedAccess: "음량 키를 쓰려면 손쉬운 사용 권한이 필요합니다.",
        softwareVolumeHelp: "Vorssaint가 낮춘 음량입니다. 모니터 자체 음량은 그대로입니다.",
        softwareVolumePausedFormat: "%@ 실행 중에는 일시 중지됩니다. 둘이 같은 소리를 처리해 두 번 재생하기 때문입니다. 사용하려면 %@을(를) 종료하세요.",
        autoOffTitle: "외부 디스플레이 사용 시 내장 디스플레이 끄기",
        autoOffCaption: "외부 디스플레이를 쓰는 동안 재시동이나 잠자기 해제 후에도 Mac 화면을 끕니다. 외부 디스플레이가 빠지면 다시 켜집니다. 직접 켜면 디스플레이 구성이 바뀔 때까지 켜져 있습니다."
    )

    static let zhHans = ExternalMonitorStrings(
        softwareVolumeTitle: "为无音量控制的输出调节音量",
        softwareVolumeCaption: "通过 HDMI 或 DisplayPort 连接的显示器和电视，以及其他 macOS 无法调低音量的输出，都会跟随音量滑块、灵动岛和音量键。Vorssaint 在声音到达输出前将其调低；最大音量时不改动声音。",
        softwareVolumeKeys: "用音量键调节",
        softwareVolumeActiveFormat: "正在调节 %@",
        softwareVolumePermission: "请允许 Vorssaint 录制系统音频，以便调低声音。",
        softwareVolumeUnavailable: "此输出已不再接受音量，正以最大音量播放。切换输出或拖动滑块即可重试。",
        softwareVolumeKeysNeedAccess: "音量键需要辅助功能权限。",
        softwareVolumeHelp: "由 Vorssaint 调低。显示器自身的音量保持不变。",
        softwareVolumePausedFormat: "%@ 运行期间已暂停：两者会处理同一声音并播放两遍。退出 %@ 即可使用。",
        autoOffTitle: "使用外接显示器时关闭内建显示器",
        autoOffCaption: "使用外接显示器期间关闭 Mac 自身屏幕，重新启动或唤醒后同样如此。外接显示器断开后屏幕会恢复。手动打开后，它会保持开启，直到显示器组合发生变化。"
    )

    static let zhTW = ExternalMonitorStrings(
        softwareVolumeTitle: "為無音量控制的輸出調整音量",
        softwareVolumeCaption: "透過 HDMI 或 DisplayPort 連接的顯示器和電視，以及其他 macOS 無法調低音量的輸出，都會跟隨音量滑桿、動態島和音量鍵。Vorssaint 會在聲音抵達輸出前將其調低；最大音量時不更動聲音。",
        softwareVolumeKeys: "用音量鍵調整",
        softwareVolumeActiveFormat: "正在調整 %@",
        softwareVolumePermission: "請允許 Vorssaint 錄製系統音訊，以便調低聲音。",
        softwareVolumeUnavailable: "此輸出已不再接受音量，正以最大音量播放。切換輸出或拖移滑桿即可重試。",
        softwareVolumeKeysNeedAccess: "音量鍵需要輔助使用權限。",
        softwareVolumeHelp: "由 Vorssaint 調低。顯示器本身的音量維持不變。",
        softwareVolumePausedFormat: "%@ 執行期間已暫停：兩者會處理同一聲音並播放兩次。結束 %@ 即可使用。",
        autoOffTitle: "使用外接顯示器時關閉內建顯示器",
        autoOffCaption: "使用外接顯示器期間關閉 Mac 本身的螢幕，重新開機或喚醒後亦然。外接顯示器中斷後螢幕會恢復。手動開啟後，它會保持開啟，直到顯示器組合改變。"
    )

    static let zhHK = ExternalMonitorStrings(
        softwareVolumeTitle: "為無音量控制的輸出調校音量",
        softwareVolumeCaption: "經 HDMI 或 DisplayPort 連接的顯示器和電視，以及其他 macOS 無法調低音量的輸出，都會跟隨音量滑桿、動態島和音量鍵。Vorssaint 會在聲音到達輸出前將其調低；最大音量時不更改聲音。",
        softwareVolumeKeys: "用音量鍵調校",
        softwareVolumeActiveFormat: "正在調校 %@",
        softwareVolumePermission: "請允許 Vorssaint 錄製系統音訊，以便調低聲音。",
        softwareVolumeUnavailable: "此輸出已不再接受音量，正以最大音量播放。切換輸出或拖移滑桿即可再試。",
        softwareVolumeKeysNeedAccess: "音量鍵需要輔助使用權限。",
        softwareVolumeHelp: "由 Vorssaint 調低。顯示器本身的音量維持不變。",
        softwareVolumePausedFormat: "%@ 執行期間已暫停：兩者會處理同一聲音並播放兩次。結束 %@ 即可使用。",
        autoOffTitle: "使用外置顯示器時關閉內置顯示器",
        autoOffCaption: "使用外置顯示器期間關閉 Mac 本身的螢幕，重新啟動或喚醒後亦然。外置顯示器中斷後螢幕會恢復。手動開啟後，它會保持開啟，直至顯示器組合改變。"
    )

    static let uk = ExternalMonitorStrings(
        softwareVolumeTitle: "Гучність для виходів без регулювання",
        softwareVolumeCaption: "Монітори й телевізори через HDMI або DisplayPort та інші виходи, гучність яких macOS не змінює, слухаються повзунка, Dynamic Island і клавіш гучності. Vorssaint притишує звук до виходу й не чіпає його на повній гучності.",
        softwareVolumeKeys: "Клавіші гучності керують нею",
        softwareVolumeActiveFormat: "Керування: %@",
        softwareVolumePermission: "Дозвольте Vorssaint запис системного звуку, щоб він міг притишувати звук.",
        softwareVolumeUnavailable: "Цей вихід перестав приймати гучність і грає на повну. Змініть вихід або посуньте повзунок, щоб повторити.",
        softwareVolumeKeysNeedAccess: "Клавішам гучності потрібен доступ до Універсального доступу.",
        softwareVolumeHelp: "Притишено Vorssaint. Власна гучність монітора не змінюється.",
        softwareVolumePausedFormat: "Призупинено, поки працює %@: обидва обробляли б той самий звук і відтворювали його двічі. Закрийте %@, щоб користуватися цим.",
        autoOffTitle: "Вимикати вбудований дисплей із зовнішнім",
        autoOffCaption: "Вимикає екран Mac, поки використовується зовнішній дисплей, зокрема після перезавантаження чи пробудження. Екран повертається, коли зовнішній дисплей від’єднано. Якщо ввімкнути його вручну, він лишиться ввімкненим до зміни дисплеїв."
    )
}
