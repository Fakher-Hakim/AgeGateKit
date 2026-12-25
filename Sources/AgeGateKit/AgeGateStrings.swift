import Foundation

/// The built-in dialog text. `{app}` and `{age}` are filled in when shown.
// why: a table instead of string catalogs, so an app with its own in-app language picker can ask for any language.
enum AgeGateStrings {
    struct Entry {
        let title: String
        let message: String

        init(_ title: String, _ reason: String, _ correction: String, _ subscription: String) {
            self.title = title
            message = [reason, correction, subscription].joined(separator: "\n\n")
        }
    }

    static let english = Entry(
        "This app isn't available for your age",
        "Your Apple Account says you're under {age}, and {app} is for people {age} and older.",
        "If this is wrong, a parent or guardian can check the age in your device's Settings.",
        "If you have a subscription, they can also manage it there.")

    /// The closest supported language to `locale`, or to the language the app is running in.
    static func language(for locale: Locale?) -> String {
        let wanted = locale.map { [$0.identifier(.bcp47)] } ?? Bundle.main.preferredLocalizations
        // why: English comes first because the first entry is the fallback when nothing matches.
        let available = ["en"] + table.keys.filter { $0 != "en" }.sorted()
        return Bundle.preferredLocalizations(from: available, forPreferences: wanted).first ?? "en"
    }

    static func isRightToLeft(_ locale: Locale?) -> Bool {
        Locale.Language(identifier: language(for: locale)).characterDirection == .rightToLeft
    }

    static let table: [String: Entry] = [
        "en": english,
        "am": Entry(
            "ይህ መተግበሪያ ለዕድሜዎ አይገኝም",
            "የApple መለያዎ ዕድሜዎ ከ{age} ዓመት በታች እንደሆነ ያሳያል፣ {app} ደግሞ {age} ዓመትና ከዚያ በላይ ለሆኑ ሰዎች ነው።",
            "ይህ ስህተት ከሆነ፣ ወላጅ ወይም አሳዳጊ በመሣሪያዎ ቅንብሮች ውስጥ ዕድሜውን ማረጋገጥ ይችላሉ።",
            "የደንበኝነት ምዝገባ ካለዎት፣ እዚያው ማስተዳደር ይችላሉ።"),
        "ar": Entry(
            "هذا التطبيق غير متاح لعمرك",
            "يشير حساب Apple الخاص بك إلى أن عمرك أقل من {age} عامًا، وتطبيق {app} مخصص لمن يبلغون {age} عامًا أو أكثر.",
            "إذا كان هذا غير صحيح، يمكن لأحد الوالدين أو الوصي التحقق من العمر في إعدادات جهازك.",
            "إذا كان لديك اشتراك، يمكنهم إدارته من هناك أيضًا."),
        "cs": Entry(
            "Tato aplikace není pro tvůj věk dostupná",
            "Podle tvého účtu Apple je ti méně než {age} let a {app} je pro uživatele od {age} let.",
            "Pokud to není správně, rodič nebo zákonný zástupce může věk zkontrolovat v Nastavení zařízení.",
            "Pokud máš předplatné, může ho tam také spravovat."),
        "da": Entry(
            "Denne app er ikke tilgængelig for din alder",
            "Ifølge din Apple-konto er du under {age} år, og {app} er for personer på {age} år og derover.",
            "Hvis det er forkert, kan en forælder eller værge tjekke alderen i Indstillinger på din enhed.",
            "Hvis du har et abonnement, kan de også administrere det der."),
        "de": Entry(
            "Diese App ist für dein Alter nicht verfügbar",
            "Laut deinem Apple Account bist du unter {age}, und {app} ist für Personen ab {age} Jahren.",
            "Falls das nicht stimmt, kann ein Elternteil oder Erziehungsberechtigter das Alter in den Einstellungen deines Geräts prüfen.",
            "Falls du ein Abo hast, kann es dort auch verwaltet werden."),
        "es": Entry(
            "Esta app no está disponible para tu edad",
            "Tu cuenta de Apple indica que tienes menos de {age} años, y {app} es para personas de {age} años o más.",
            "Si no es correcto, tu padre, madre o tutor puede comprobar la edad en los Ajustes del dispositivo.",
            "Si tienes una suscripción, también puede gestionarla ahí."),
        "es-419": Entry(
            "Esta app no está disponible para tu edad",
            "Tu cuenta de Apple indica que tienes menos de {age} años, y {app} es para personas de {age} años o más.",
            "Si no es correcto, tu padre, madre o tutor puede verificar la edad en la Configuración del dispositivo.",
            "Si tienes una suscripción, también puede administrarla ahí."),
        "fi": Entry(
            "Tämä appi ei ole saatavilla ikäisellesi",
            "Apple-tilisi mukaan olet alle {age}-vuotias, ja {app} on tarkoitettu vähintään {age}-vuotiaille.",
            "Jos tämä on väärin, vanhempi tai huoltaja voi tarkistaa iän laitteesi Asetuksista.",
            "Jos sinulla on tilaus, hän voi hallita myös sitä siellä."),
        "fil": Entry(
            "Hindi available ang app na ito para sa edad mo",
            "Ayon sa iyong Apple Account, wala ka pang {age} taong gulang, at ang {app} ay para sa mga taong {age} taong gulang pataas.",
            "Kung mali ito, puwedeng tingnan ng magulang o tagapag-alaga ang edad sa Settings ng iyong device.",
            "Kung may subscription ka, puwede rin nila itong pamahalaan doon."),
        "fr": Entry(
            "Cette app n'est pas disponible pour ton âge",
            "Ton compte Apple indique que tu as moins de {age} ans, et {app} est réservée aux personnes de {age} ans et plus.",
            "Si c'est une erreur, un parent ou un tuteur peut vérifier l'âge dans les Réglages de ton appareil.",
            "Si tu as un abonnement, il peut aussi le gérer à cet endroit."),
        "hi": Entry(
            "यह ऐप आपकी उम्र के लिए उपलब्ध नहीं है",
            "आपके Apple खाते के अनुसार आपकी उम्र {age} साल से कम है, और {app} {age} साल या उससे ज़्यादा उम्र के लोगों के लिए है।",
            "अगर यह गलत है, तो माता-पिता या अभिभावक आपके डिवाइस की सेटिंग्स में उम्र जाँच सकते हैं।",
            "अगर आपका सब्सक्रिप्शन है, तो वे उसे भी वहीं मैनेज कर सकते हैं।"),
        "hu": Entry(
            "Ez az app a te korodban nem érhető el",
            "Az Apple-fiókod szerint még nem vagy {age} éves, a(z) {app} pedig {age} éves kortól használható.",
            "Ha ez téves, egy szülő vagy gondviselő ellenőrizheti az életkort az eszköz Beállításaiban.",
            "Ha van előfizetésed, azt is ott kezelheti."),
        "id": Entry(
            "App ini tidak tersedia untuk usiamu",
            "Akun Apple kamu menunjukkan bahwa usiamu di bawah {age} tahun, dan {app} ditujukan untuk orang berusia {age} tahun ke atas.",
            "Jika ini salah, orang tua atau wali dapat memeriksa usia di Pengaturan perangkatmu.",
            "Jika kamu memiliki langganan, mereka juga dapat mengelolanya di sana."),
        "is": Entry(
            "Þetta forrit er ekki í boði fyrir þinn aldur",
            "Samkvæmt Apple-reikningnum þínum ertu yngri en {age} ára, en {app} er fyrir {age} ára og eldri.",
            "Ef þetta er rangt getur foreldri eða forráðamaður athugað aldurinn í stillingum tækisins.",
            "Ef þú ert með áskrift er líka hægt að stjórna henni þar."),
        "it": Entry(
            "Questa app non è disponibile per la tua età",
            "Il tuo account Apple indica che hai meno di {age} anni e {app} è riservata a chi ha almeno {age} anni.",
            "Se non è corretto, un genitore o tutore può controllare l'età nelle Impostazioni del dispositivo.",
            "Se hai un abbonamento, può gestirlo anche da lì."),
        "ja": Entry(
            "このアプリはあなたの年齢ではご利用いただけません",
            "Apple Accountの情報では{age}歳未満となっています。{app}は{age}歳以上の方を対象としています。",
            "間違っている場合は、保護者の方がデバイスの「設定」で年齢を確認できます。",
            "サブスクリプションをご利用中の場合も、そこで管理できます。"),
        "ko": Entry(
            "이 앱은 회원님의 연령에서 사용할 수 없습니다",
            "Apple 계정에 만 {age}세 미만으로 등록되어 있습니다. {app} 앱은 만 {age}세 이상만 사용할 수 있습니다.",
            "정보가 잘못된 경우 부모님이나 보호자가 기기의 설정에서 나이를 확인할 수 있습니다.",
            "구독 중인 경우 구독도 설정에서 관리할 수 있습니다."),
        "ms": Entry(
            "App ini tidak tersedia untuk umur anda",
            "Akaun Apple anda menunjukkan anda berumur bawah {age} tahun, dan {app} adalah untuk mereka yang berumur {age} tahun ke atas.",
            "Jika ini tidak betul, ibu bapa atau penjaga boleh menyemak umur dalam Tetapan peranti anda.",
            "Jika anda mempunyai langganan, mereka juga boleh menguruskannya di sana."),
        "nb": Entry(
            "Denne appen er ikke tilgjengelig for din alder",
            "Ifølge Apple-kontoen din er du under {age} år, og {app} er for personer som er {age} år eller eldre.",
            "Hvis dette er feil, kan en forelder eller foresatt sjekke alderen i Innstillinger på enheten.",
            "Hvis du har et abonnement, kan de også administrere det der."),
        "nl": Entry(
            "Deze app is niet beschikbaar voor jouw leeftijd",
            "Volgens je Apple-account ben je jonger dan {age}, en {app} is voor mensen van {age} jaar en ouder.",
            "Als dit niet klopt, kan een ouder of voogd de leeftijd controleren in Instellingen op je apparaat.",
            "Als je een abonnement hebt, kan dat daar ook worden beheerd."),
        "pl": Entry(
            "Ta aplikacja nie jest dostępna dla osób w Twoim wieku",
            "Według Twojego konta Apple nie masz ukończonych {age} lat, a {app} jest dla osób, które mają co najmniej {age} lat.",
            "Jeśli to błąd, rodzic lub opiekun może sprawdzić wiek w Ustawieniach urządzenia.",
            "Jeśli masz subskrypcję, można nią tam również zarządzać."),
        "pt-BR": Entry(
            "Este app não está disponível para a sua idade",
            "Sua Conta Apple indica que você tem menos de {age} anos, e {app} é para pessoas com {age} anos ou mais.",
            "Se isso estiver errado, seu pai, mãe ou responsável pode verificar a idade nos Ajustes do dispositivo.",
            "Se você tiver uma assinatura, também será possível gerenciá-la ali."),
        "pt-PT": Entry(
            "Esta app não está disponível para a tua idade",
            "A tua conta Apple indica que tens menos de {age} anos, e {app} destina-se a pessoas com {age} anos ou mais.",
            "Se não estiver correto, um dos pais ou o tutor pode verificar a idade nas Definições do dispositivo.",
            "Se tiveres uma assinatura, também é possível geri-la aí."),
        "ro": Entry(
            "Această aplicație nu este disponibilă pentru vârsta ta",
            "Contul tău Apple arată că ai sub {age} ani, iar {app} este pentru persoane de cel puțin {age} ani.",
            "Dacă nu este corect, un părinte sau tutore poate verifica vârsta în Configurările dispozitivului.",
            "Dacă ai un abonament, îl poate gestiona tot acolo."),
        "ru": Entry(
            "Это приложение недоступно для твоего возраста",
            "Судя по твоему аккаунту Apple, тебе меньше {age} лет, а {app} предназначено для людей от {age} лет.",
            "Если это ошибка, родитель или опекун может проверить возраст в Настройках устройства.",
            "Если у тебя есть подписка, управлять ею можно там же."),
        "sv": Entry(
            "Den här appen är inte tillgänglig för din ålder",
            "Enligt ditt Apple-konto är du under {age} år, och {app} är för personer som är {age} år eller äldre.",
            "Om det är fel kan en förälder eller vårdnadshavare kontrollera åldern i Inställningar på enheten.",
            "Om du har en prenumeration kan de även hantera den där."),
        "th": Entry(
            "แอปนี้ไม่พร้อมให้บริการสำหรับอายุของคุณ",
            "บัญชี Apple ของคุณระบุว่าคุณอายุต่ำกว่า {age} ปี และ {app} มีไว้สำหรับผู้ที่มีอายุ {age} ปีขึ้นไป",
            "หากข้อมูลนี้ไม่ถูกต้อง พ่อแม่หรือผู้ปกครองสามารถตรวจสอบอายุได้ในการตั้งค่าของอุปกรณ์",
            "หากคุณมีการสมัครรับ ผู้ปกครองก็สามารถจัดการได้ที่นั่นเช่นกัน"),
        "tr": Entry(
            "Bu uygulama yaşın için uygun değil",
            "Apple Hesabına göre {age} yaşından küçüksün ve {app}, {age} yaş ve üzeri kişiler içindir.",
            "Bu yanlışsa ebeveynin veya vasin, aygıtının Ayarlar bölümünden yaşı kontrol edebilir.",
            "Aboneliğin varsa onu da oradan yönetebilir."),
        "uk": Entry(
            "Ця програма недоступна для твого віку",
            "За даними твого облікового запису Apple, тобі менше {age} років, а {app} призначено для людей від {age} років.",
            "Якщо це помилка, хтось із батьків або опікун може перевірити вік у Параметрах пристрою.",
            "Якщо в тебе є підписка, керувати нею можна там само."),
        "ur": Entry(
            "یہ ایپ آپ کی عمر کے لیے دستیاب نہیں ہے",
            "آپ کے Apple اکاؤنٹ کے مطابق آپ کی عمر {age} سال سے کم ہے، اور {app} {age} سال یا اس سے زیادہ عمر کے لوگوں کے لیے ہے۔",
            "اگر یہ غلط ہے تو والدین یا سرپرست آپ کے آلے کی سیٹنگز میں عمر چیک کر سکتے ہیں۔",
            "اگر آپ کی سبسکرپشن ہے تو وہ اسے بھی وہیں سے منظم کر سکتے ہیں۔"),
        "uz": Entry(
            "Bu ilova sizning yoshingiz uchun mavjud emas",
            "Apple hisobingizga ko'ra yoshingiz {age} dan kichik, {app} esa {age} va undan katta yoshdagilar uchun.",
            "Agar bu noto'g'ri bo'lsa, ota-onangiz yoki vasiyingiz yoshni qurilmangiz Sozlamalarida tekshirishi mumkin.",
            "Obunangiz bo'lsa, uni ham o'sha yerda boshqarishlari mumkin."),
        "vi": Entry(
            "Ứng dụng này không dành cho độ tuổi của bạn",
            "Tài khoản Apple của bạn cho biết bạn dưới {age} tuổi, còn {app} dành cho người từ {age} tuổi trở lên.",
            "Nếu thông tin này không đúng, cha mẹ hoặc người giám hộ có thể kiểm tra độ tuổi trong Cài đặt của thiết bị.",
            "Nếu bạn có gói đăng ký, họ cũng có thể quản lý gói tại đó."),
        "zh-Hans": Entry(
            "此 App 不适用于你的年龄",
            "你的 Apple 账户显示你未满 {age} 岁，而 {app} 仅供 {age} 岁及以上的人士使用。",
            "如果信息有误，家长或监护人可以在设备的“设置”中核对年龄。",
            "如果你有订阅，也可以在那里管理。"),
        "zh-Hant": Entry(
            "此 App 不適用於你的年齡",
            "你的 Apple 帳號顯示你未滿 {age} 歲，而 {app} 僅供 {age} 歲以上的人士使用。",
            "如果資訊有誤，家長或監護人可以在裝置的「設定」中確認年齡。",
            "如果你有訂閱項目，也可以在那裡管理。"),
    ]
}
