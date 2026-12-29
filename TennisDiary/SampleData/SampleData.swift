import Foundation

/// Dummy data from the design. The only place it lives, so it can be deleted in one go.
nonisolated enum SampleData {
    /// "Today" in the design.
    static let now = date(9, 12, 0)

    static func date(_ day: Int, _ hour: Int = 12, _ minute: Int = 0, month: Int = 12, year: Int = 2026) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    /// Names and texts that people would type. They have their own table, so it goes away together with this file.
    private static func t(_ key: String) -> String {
        Bundle.main.localizedString(forKey: key, value: key, table: "SampleData")
    }

    static let city = t("София")
    static let court = t("ТК Академик, корт 3")
    static let latestNote = t("Добра работа на краката днес. Кикът вече скача, но при умора подхвърляш твърде напред — прочети съвет 1 преди утре.")

    // MARK: People

    static let georgi = Coach(
        id: "georgi", name: t("Георги Иванов"), email: "georgi@example.com", phone: "+359 00 000 0001", sports: [.tennis, .padel], club: t("ТК Академик"),
        bio: t("Тренирам деца и възрастни от 12 години. След всяка тренировка получаваш бележка и съвети за следващата."),
        specialties: t("Сервис, бекхенд, начинаещи")
    )
    static let elena = Coach(id: "elena", name: t("Елена Димитрова"), phone: "+359 00 000 0002", sports: [.padel], club: t("Падел клуб Изток"))
    static let myCoaches = [georgi, elena]

    static let coachResults = [
        Coach(
            id: "nikolay", name: t("Николай Стоянов"), sports: [.tennis, .padel], club: t("ТК Лекс"),
            bio: t("Работя с играчи, които искат да играят турнири. Всяка тренировка е с ясен план и домашно между тренировките."),
            specialties: t("Сервис, състезатели, тактика, двойки")
        ),
        Coach(id: "desislava", name: t("Десислава Колева"), sports: [.tennis], club: t("ТК Академик")),
        Coach(id: "martin", name: t("Мартин Генов"), sports: [.padel], club: t("Падел клуб Изток")),
        Coach(id: "iva", name: t("Ива Маринова"), sports: [.tennis], club: t("ТК Диана")),
    ]

    static let maria = Player(
        id: "maria", name: t("Мария Петрова"), email: "maria@example.com", phone: "+359 00 000 0003", sports: [.tennis, .padel],
        lastSession: date(7), openAdviceCount: 3, lastSport: .tennis
    )
    static let ivan = Player(id: "ivan", name: t("Иван Колев"), sports: [.tennis], lastSession: date(9), openAdviceCount: 1, lastSport: .tennis)
    static let nia = Player(id: "nia", name: t("Ния Петрова"), sports: [.padel], lastSession: date(4), lastSport: .padel)
    static let players = [
        maria, ivan, nia,
        Player(id: "boris", name: t("Борис Ангелов"), sports: [.tennis], lastSession: date(3), openAdviceCount: 2, lastSport: .tennis),
        Player(id: "kalina", name: t("Калина Тодорова"), sports: [.tennis], lastSession: date(28, month: 11), lastSport: .tennis),
    ]

    static let joinRequests = [
        JoinRequest(
            id: "kaloyan", name: t("Калоян Георгиев"), sentText: t("Заявка · преди 2 ч"),
            message: t("Играя от две години и искам да вдигна сервиса си преди турнира през март. Мога вечер след 18:00.")
        ),
        JoinRequest(id: "simona", name: t("Симона Асенова"), sentText: t("Заявка · вчера")),
    ]

    static let groupMembers = [
        GroupMember(id: "maria", name: t("Мария Петрова (ти)"), detail: t("Собственик"), isOwner: true),
        GroupMember(id: "ivan-p", name: t("Иван Петров"), detail: t("Присъедини се на 2 дек")),
        GroupMember(id: "nia", name: t("Ния Петрова"), detail: t("Присъедини се на 2 дек")),
    ]

    static let inviteCode = "K7P4QX"
    static let groupCode = "TQ8K2M"
    /// The only password the delete-account mock accepts, so both outcomes can be seen.
    static let password = "tenis2026"
    /// The only reset code the mock rejects, so the error can be seen.
    static let wrongResetCode = "000000"

    // MARK: Trainings

    static let serveDrills = [
        Drill(title: t("Кик сервис към бекхенда"), detail: t("4 серии × 12 сервиса")),
        Drill(title: t("Подхвърляне без удар"), detail: t("30 пъти, топката пада на една точка")),
        Drill(title: t("Игра до 7 само с втори сервис"), detail: t("2 гейма")),
    ]

    static let nextTraining = Training(
        id: "next", title: t("Втори сервис — кик"), focus: t("Втори сервис — кик с повече въртене"), sport: .tennis, coach: georgi,
        start: date(10, 18), location: t("ТК Академик, корт 3"), drills: serveDrills, goal: t("70% вкарани втори сервиси")
    )

    static let lastTraining = Training(
        id: "last", title: t("Втори сервис — кик"), focus: t("Втори сервис — кик с повече въртене"), sport: .tennis, coach: georgi,
        start: date(7, 18), location: t("ТК Академик, корт 3"), drills: serveDrills, goal: t("70% вкарани втори сервиси"), isDone: true,
        note: .init(
            text: t("Кикът вече скача по-високо и стабилно. При умора подхвърляш твърде напред и губиш въртенето. Следващия път започваме с подхвърлянията."),
            date: date(7, 19, 42)
        ),
        log: .init(rating: 4, text: t("Последните два гейма бяха най-добри. Ръката ме умори към края."), isShared: true)
    )

    static let upcoming = [
        Training(id: "glass", title: t("Игра от стъклото"), sport: .padel, coach: elena, start: date(11, 7, 30), location: t("Падел клуб Изток")),
        Training(id: "match", title: t("Мач-тренировка"), sport: .tennis, coach: georgi, start: date(12, 10), location: t("ТК Академик, корт 3")),
        Training(id: "backhand", title: t("Бекхенд по линията"), sport: .tennis, coach: georgi, start: date(14, 18), location: t("ТК Академик, корт 3")),
    ]

    /// The player's history. Together with the solo sessions: 12 in the last 30 days, as the coach sees them.
    static let pastTrainings = [
        lastTraining,
        past("2026-12-04", 4, 7, title: t("Игра от стъклото"), sport: .padel, coach: elena, note: t("Четеш отскока добре. Следващата седмица работим на мрежата.")),
        past("2026-12-03", 3, 18, title: t("Бекхенд по линията"), log: .init(rating: 3, text: t("Бекхендът влиза, когато не бързам с подготовката."))),
        past("2026-11-30", 30, 18, month: 11, title: t("Втори сервис — подхвърляне"), log: .init(rating: 4, text: t("Топката вече пада на едно място."))),
        past("2026-11-26", 26, 7, month: 11, title: t("Воле от двете страни"), sport: .padel, coach: elena, log: .init(rating: 5, text: t("Най-добрата ми тренировка по падел досега."))),
        past("2026-11-23", 23, 18, month: 11, title: t("Форхенд от средата"), log: .init(rating: 3, text: t("Закъснявам с подготовката."))),
        past("2026-11-19", 19, 18, month: 11, title: t("Мач-тренировка"), log: .init(rating: 4, text: t("Спечелих втория сет със 7:5."))),
        past("2026-11-14", 14, 10, month: 11, title: t("Ретур на втори сервис"), log: .init(rating: 3, text: "")),
        past("2026-10-29", 29, 18, month: 10, title: t("Бекхенд слайс"), log: .init(rating: 4, text: t("Слайсът остава ниско."))),
        past("2026-10-22", 22, 18, month: 10, title: t("Работа на краката"), log: .init(rating: 3, text: "")),
    ]

    private static func past(
        _ id: String, _ day: Int, _ hour: Int, month: Int = 12, title: String, sport: Sport = .tennis, coach: Coach = georgi,
        note: String? = nil, log: PlayerLog? = nil
    ) -> Training {
        let start = date(day, hour, month: month)
        return Training(
            id: id, title: title, focus: title, sport: sport, coach: coach, start: start, location: coach.club, drills: serveDrills, isDone: true,
            note: note.map { .init(text: $0, date: start.addingTimeInterval(2 * 60 * 60)) }, log: log
        )
    }

    static let soloSessions = [
        SoloSession(
            id: "dec-9", sport: .tennis, start: date(9, 8), focus: t("Сервис — кик и подхвърляне"), rating: 4,
            notes: t("Кикът вече скача по-високо. Подхвърлянето бяга напред, когато се уморя.")
        ),
        SoloSession(id: "nov-28", sport: .tennis, start: date(28, 11, month: 11), minutes: 45, focus: t("Воле до стена"), rating: 3),
        SoloSession(id: "nov-21", sport: .padel, start: date(21, 9, month: 11), focus: t("Отскок от задното стъкло"), rating: 2, notes: t("Още не усещам разстоянието."), isShared: false),
        SoloSession(id: "nov-12", sport: .tennis, start: date(12, 17, month: 11), minutes: 30, focus: t("Подхвърляния без удар"), rating: 4),
    ]

    static let advice = [
        AdviceItem(id: 1, text: t("Подхвърляй топката над лявото рамо при кик сервиса"), coachName: t("Георги Иванов"), due: date(10), trainingID: "last"),
        AdviceItem(id: 2, text: t("30 подхвърляния без удар — топката пада на една точка"), coachName: t("Георги Иванов"), due: date(10), trainingID: "last"),
        AdviceItem(id: 3, text: t("Гледай точката на контакт до края на бекхенда"), coachName: t("Георги Иванов"), due: date(10), trainingID: "last"),
        AdviceItem(id: 4, text: t("Стой странично, когато топката отскача от стъклото"), coachName: t("Елена Димитрова"), due: date(11)),
        AdviceItem(id: 7, text: t("Снимай пет втори сервиса и ги прегледай преди тренировката"), coachName: t("Георги Иванов"), due: date(14)),
        AdviceItem(id: 5, text: t("10 минути воле до стена в почивните дни"), coachName: t("Елена Димитрова"), due: date(11), isDone: true),
        AdviceItem(id: 6, text: t("Разтягане на прасците след всяка тренировка"), coachName: t("Елена Димитрова"), due: date(11), isDone: true),
    ]

    // MARK: Coach

    static let calendar = [
        training("mon", 7, 18, player: maria, sport: .tennis, focus: t("Втори сервис — кик"), review: .init(
            note: lastTraining.note!.text,
            advice: advice.prefix(3).map { AdviceDraft(text: $0.text) },
            due: date(10, 18)
        ), log: lastTraining.log),
        training("wed", 9, 9, minutes: 60, player: ivan, sport: .tennis, focus: t("Форхенд от средата")),
        CalendarEntry(id: "court", start: date(10, 7), end: date(10, 8, 30), kind: .block(Block(kind: .court, note: t("ТК Академик, корт 3")))),
        CalendarEntry(id: "rest", start: date(10, 12, 30), end: date(10, 14), kind: .block(Block(kind: .timeOff))),
        training("ivan", 10, 16, minutes: 60, player: ivan, sport: .tennis, focus: t("Форхенд от средата")),
        training("maria", 10, 18, player: maria, sport: .tennis, focus: t("Втори сервис — кик")),
        training("nia", 10, 19, 30, minutes: 60, player: nia, sport: .padel, focus: nil),
        training("fri", 11, 17, minutes: 60, player: nia, sport: .padel, focus: t("Игра на мрежата")),
        training("sat", 12, 10, player: maria, sport: .tennis, focus: t("Мач-тренировка")),
        CalendarEntry(id: "holiday", start: date(24, 0), end: date(27, 0), kind: .block(Block(kind: .timeOff, note: t("Коледа")))),
        training("next-week", 15, 17, minutes: 60, player: nia, sport: .padel, focus: t("Игра на мрежата")),
    ]

    /// `focus: nil` is a training without a plan.
    private static func training(
        _ id: String, _ day: Int, _ hour: Int, _ minute: Int = 0, minutes: Double = 90, player: Player, sport: Sport, focus: String?,
        review: CoachedTraining.Review? = nil, log: PlayerLog? = nil
    ) -> CalendarEntry {
        let start = date(day, hour, minute)
        let training = CoachedTraining(
            player: player, sport: sport, focus: focus ?? "", drills: focus == nil ? [] : serveDrills,
            goal: focus == nil ? "" : t("70% вкарани втори сервиси"), review: review, log: log
        )
        return CalendarEntry(id: id, start: start, end: start.addingTimeInterval(minutes * 60), kind: .training(training))
    }

    static let notifications = [
        AppNotification(id: 1, title: t("Нов план за утре"), text: t("Георги Иванов добави план за „Втори сервис — кик“."), date: date(9, 10, 20), target: .training(nextTraining)),
        AppNotification(id: 2, title: t("3 нови съвета"), text: t("Георги Иванов · до утре"), date: date(9, 9, 5), target: .advice),
        AppNotification(id: 3, title: t("Бележка след тренировката"), text: t("Георги Иванов: „Кикът вече скача по-високо и стабилно.“"), date: date(7, 19, 42), target: .training(lastTraining), isRead: true),
        AppNotification(id: 4, title: t("Нова тренировка"), text: t("Елена Димитрова · пт, 11 дек, 07:30"), date: date(6, 18, 10), target: .training(upcoming[0]), isRead: true),
        AppNotification(id: 6, title: t("Тренировката на сб, 5 дек е отменена"), text: t("Елена Димитрова: „Спешен ангажимент, ще ти предложа нов час.“"), date: date(4, 16, 0), target: .coach(elena), isRead: true),
        AppNotification(id: 5, title: t("Елена Димитрова прие заявката ти"), text: t("Вече вижда тренировките и записите ти."), date: date(2, 12, 30), target: .coach(elena), isRead: true),
    ]

    static let timeline = [
        TimelineEntry(
            id: 1, kind: .solo, date: date(9), title: t("Сервис — кик и подхвърляне"), sport: .tennis, detail: t("Самостоятелна · 60 мин"),
            text: t("Кикът вече скача по-високо. Подхвърлянето бяга напред, когато се уморя."), footer: t("Оценка 4 от 5 · споделена")
        ),
        TimelineEntry(id: 2, kind: .advice, date: date(9), title: t("Отметнат съвет"), detail: t("От Елена Димитрова"), text: t("10 минути воле до стена в почивните дни")),
        TimelineEntry(
            id: 3, kind: .coached, date: date(7), title: t("Втори сервис — кик"), sport: .tennis, detail: t("С теб · 90 мин"),
            text: t("Твоята бележка: кикът скача по-високо; при умора подхвърля напред."), footer: t("План · запис 4 от 5 · 3 съвета")
        ),
        TimelineEntry(
            id: 4, kind: .coached, date: date(4), title: t("Игра от стъклото"), sport: .padel, detail: t("С Елена Димитрова · 90 мин"),
            text: t("Бележка на Елена: чете отскока добре, следващата седмица работим на мрежата."), footer: t("2 съвета")
        ),
        TimelineEntry(
            id: 5, kind: .coached, date: date(3), title: t("Бекхенд по линията"), sport: .tennis, detail: t("С теб · 90 мин"),
            text: t("Запис на Мария: бекхендът влиза, когато не бързам с подготовката."), footer: t("Запис 3 от 5")
        ),
    ]
}
