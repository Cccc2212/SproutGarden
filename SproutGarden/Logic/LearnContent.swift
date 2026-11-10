import Foundation

/// One small thing to learn in a wellbeing area. Shown in the guide carousels.
/// Learning a topic adds guide points (+20) to its tree once per week.
struct LearnTopic: Identifiable {
    let id: UUID
    let tree: TreeKind
    let title: String
    let summary: String
    let details: [String]
    let tryThis: String
    let minutes: Int
    let sourceName: String?
    let sourceURL: String?
}

/// Sources were checked in November 2026. Keep the wording close to what each source says.
enum LearnContent {

    static func topics(for tree: TreeKind) -> [LearnTopic] {
        topics.filter { $0.tree == tree }
    }

    static func topic(id: UUID) -> LearnTopic? {
        topics.first { $0.id == id }
    }

    static let topics: [LearnTopic] = [

        // MARK: Physical

        LearnTopic(
            id: UUID(uuidString: "008B6EB5-4708-421A-AD77-3EFDD948B51C")!,
            tree: .physical,
            title: "How much movement adults need",
            summary: "Australia’s guidelines suggest 2½ to 5 hours of moderate activity across a week. Small bits add up.",
            details: [
                "For adults aged 18 to 64, the guidelines suggest 150 to 300 minutes of moderate activity, or 75 to 150 minutes of vigorous activity, each week. You can mix the two.",
                "They also suggest muscle-strengthening activities on at least 2 days a week.",
                "If that sounds like a lot, start smaller. Walking between classes, taking the stairs and short walks all count towards the week."
            ],
            tryThis: "Take the longer way to your next class today.",
            minutes: 2,
            sourceName: "Australian Government – Physical activity and sedentary behaviour guidelines for adults (18 to 64 years)",
            sourceURL: "https://www.health.gov.au/resources/publications/physical-activity-and-sedentary-behaviour-guidelines-adults-18-to-64-years-fact-sheet"
        ),

        LearnTopic(
            id: UUID(uuidString: "F430B188-8708-4BF0-832A-A6F99AF052EB")!,
            tree: .physical,
            title: "Break up long sitting",
            summary: "The same guidelines say to break up long periods of sitting as often as you can.",
            details: [
                "Study days can mean hours in a chair. The guidelines suggest keeping long stretches of sitting to a minimum.",
                "Breaking it up can be small: stand while you read, stretch between tasks, or walk to refill your water.",
                "A cue makes it easier to remember, like standing up at the end of every lecture video."
            ],
            tryThis: "Pick one cue today that means “stand up and stretch”.",
            minutes: 1,
            sourceName: "Australian Government – Physical activity and sedentary behaviour guidelines for adults (18 to 64 years)",
            sourceURL: "https://www.health.gov.au/resources/publications/physical-activity-and-sedentary-behaviour-guidelines-adults-18-to-64-years-fact-sheet"
        ),

        LearnTopic(
            id: UUID(uuidString: "230A6C7B-1B43-406B-86EC-CBFEEC6DDC7B")!,
            tree: .physical,
            title: "Water and your body",
            summary: "Water helps with digestion, removing waste and controlling body temperature.",
            details: [
                "Healthdirect describes water as an essential part of a healthy, balanced diet.",
                "Signs you may need more include thirst, dark-coloured urine, headaches, tiredness and feeling light-headed.",
                "Try to drink before you feel thirsty, especially when it’s hot or you’re active. Carrying a bottle helps."
            ],
            tryThis: "Fill a water bottle and keep it next to you while you study.",
            minutes: 1,
            sourceName: "Healthdirect Australia – Drinking water and your health",
            sourceURL: "https://www.healthdirect.gov.au/drinking-water-and-your-health"
        ),

        LearnTopic(
            id: UUID(uuidString: "FD927680-857A-48FF-A444-88AFCB6BB788")!,
            tree: .physical,
            title: "A steadier sleep routine",
            summary: "Most adults need about 7 to 8 hours of sleep. Regular times help.",
            details: [
                "The Sleep Health Foundation suggests going to bed and getting up at roughly the same times each day.",
                "Caffeine in coffee, tea and cola is a stimulant that can keep you awake, so watch how late you have it.",
                "Keep your bed for sleep, and try charging your phone outside the bedroom."
            ],
            tryThis: "Choose a wake-up time and keep it for the next three days.",
            minutes: 2,
            sourceName: "Sleep Health Foundation – Ten tips for a good night’s sleep",
            sourceURL: "https://www.sleephealthfoundation.org.au/tips-for-a-good-night-s-sleep.html"
        ),

        LearnTopic(
            id: UUID(uuidString: "B5075EAA-42E9-4005-9A88-0D1C4CA145F0")!,
            tree: .physical,
            title: "Quick desk stretches",
            summary: "A minute of gentle stretching can ease stiff shoulders after a long lecture.",
            details: [
                "Roll your shoulders back slowly a few times.",
                "Reach both arms up, then gently lean to each side.",
                "Keep it comfortable. Stop if anything hurts."
            ],
            tryThis: "Stretch for one minute when your next class ends.",
            minutes: 1,
            sourceName: nil,
            sourceURL: nil
        ),
        LearnTopic(
            id: UUID(uuidString: "F30A3285-6944-4213-B530-BAD8F7C4894B")!,
            tree: .physical,
            title: "Snacks that keep you going",
            summary: "Long study days are easier when you plan a snack instead of skipping food.",
            details: [
                "Pack something simple, like fruit, nuts or yoghurt, before you leave.",
                "Eating something small between classes can stop you running on empty.",
                "Pair it with water and a short walk to the kitchen or café."
            ],
            tryThis: "Put one snack in your bag for tomorrow.",
            minutes: 1,
            sourceName: nil,
            sourceURL: nil
        ),

        // MARK: Mental

        LearnTopic(
            id: UUID(uuidString: "05738BFC-1CA3-4DDD-8185-01A1B55F7D51")!,
            tree: .mental,
            title: "A couple of minutes of breathing",
            summary: "Breathing exercises only take a few minutes and help most when you practise them regularly.",
            details: [
                "NHS inform suggests breathing exercises can be done in a couple of minutes, wherever you are.",
                "Get comfortable, let your shoulders drop, and breathe in gently and out slowly without forcing it.",
                "You get the most benefit by making it part of your routine, for example twice a day."
            ],
            tryThis: "Do the 3-minute breathing reset challenge before your next study block.",
            minutes: 2,
            sourceName: "NHS inform – Breathing and relaxation exercises for stress",
            sourceURL: "https://www.nhsinform.scot/healthy-living/mental-wellbeing/stress/breathing-and-relaxation-exercises-for-stress/"
        ),

        LearnTopic(
            id: UUID(uuidString: "3AB3A889-D820-458E-89DD-0BE93D74B52B")!,
            tree: .mental,
            title: "Rest your eyes: 20-20-20",
            summary: "Every 20 minutes, look at something about 6 metres (20 feet) away for 20 seconds.",
            details: [
                "Long screen sessions can leave your eyes feeling tired, dry or uncomfortable.",
                "In a small 2022 study from Aston University, people who took these short breaks had fewer eye-strain symptoms over two weeks.",
                "The symptoms came back when people stopped taking the breaks, so it works best as a habit."
            ],
            tryThis: "Look out a window for 20 seconds right now.",
            minutes: 1,
            sourceName: "Aston University via EurekAlert! (2022) – Testing the 20-20-20 rule",
            sourceURL: "https://www.eurekalert.org/news-releases/965502"
        ),

        LearnTopic(
            id: UUID(uuidString: "719A0316-5728-4284-A113-7B9AEA86E696")!,
            tree: .mental,
            title: "Winding down before bed",
            summary: "Stopping screens about an hour before bed can help you settle.",
            details: [
                "The Sleep Health Foundation suggests settling worries earlier in the day rather than at bedtime.",
                "It also suggests stopping screen use about an hour before bed and practising a relaxation technique.",
                "A short wind-down routine tells your body the day is finishing."
            ],
            tryThis: "Write tomorrow’s to-do list before dinner tonight.",
            minutes: 2,
            sourceName: "Sleep Health Foundation – Ten tips for a good night’s sleep",
            sourceURL: "https://www.sleephealthfoundation.org.au/tips-for-a-good-night-s-sleep.html"
        ),

        LearnTopic(
            id: UUID(uuidString: "5C259172-8FF6-4287-9901-8127E4139E28")!,
            tree: .mental,
            title: "One thing at a time",
            summary: "Switching between tasks can make study feel harder. Focusing on one thing helps.",
            details: [
                "Pick one task and close the tabs you don’t need for it.",
                "Put your phone face down or in another room for a short block.",
                "When the block ends, take a real break before the next task."
            ],
            tryThis: "Choose one task and work on only that for 15 minutes.",
            minutes: 2,
            sourceName: nil,
            sourceURL: nil
        ),
        LearnTopic(
            id: UUID(uuidString: "66312FED-9C07-4A4A-8E17-7E088EE45C14")!,
            tree: .mental,
            title: "Noticing the good bits",
            summary: "Ending the day by noticing small good moments is a simple way to reflect.",
            details: [
                "Think of three things that went okay today, even tiny ones.",
                "Write them down or just say them to yourself.",
                "On hard days, “I got through it” counts too."
            ],
            tryThis: "Tonight, write down three good things from your day.",
            minutes: 1,
            sourceName: nil,
            sourceURL: nil
        ),

        // MARK: Social

        LearnTopic(
            id: UUID(uuidString: "F9D0F084-29FF-4A59-A311-FCFFB4590835")!,
            tree: .social,
            title: "Why connection matters",
            summary: "About 1 in 6 people worldwide are affected by loneliness, according to the WHO.",
            details: [
                "In 2025 the World Health Organization reported that strong social connection is linked to better health and a lower risk of early death.",
                "It found 17% to 21% of people aged 13 to 29 reported feeling lonely, with the highest rates among teenagers.",
                "Feeling lonely is common, especially when you’re new somewhere. Small, regular contact still counts."
            ],
            tryThis: "Send a message to someone you haven’t spoken to in a while.",
            minutes: 2,
            sourceName: "World Health Organization (2025) – Social connection linked to improved health and reduced risk of early death",
            sourceURL: "https://www.who.int/news/item/30-06-2025-social-connection-linked-to-improved-heath-and-reduced-risk-of-early-death"
        ),

        LearnTopic(
            id: UUID(uuidString: "3422D32F-C6B5-4CDD-9CE5-9AFA29F8CF24")!,
            tree: .social,
            title: "Small ways to reach out",
            summary: "Connection doesn’t need a big plan. Short, everyday moments add up.",
            details: [
                "Reply to a group chat, say hi to someone before class, or ask a classmate how their week is going.",
                "Suggest something easy and low-pressure, like a coffee or a walk between classes.",
                "If it doesn’t work out this time, that’s okay. Try again another day."
            ],
            tryThis: "Ask one person how their day is going, and listen to the answer.",
            minutes: 1,
            sourceName: nil,
            sourceURL: nil
        ),

        LearnTopic(
            id: UUID(uuidString: "AD142E67-F08E-4990-AB39-E125F411641B")!,
            tree: .social,
            title: "Finding your people on campus",
            summary: "Shared interests make it easier to start talking.",
            details: [
                "Clubs, societies and study groups give you a reason to meet the same people more than once.",
                "Going with a friend, or going early to say hello before it gets busy, can make the first time easier.",
                "You don’t have to commit straight away. Trying one event is enough for now."
            ],
            tryThis: "Look up one club or event this week that matches something you enjoy.",
            minutes: 2,
            sourceName: nil,
            sourceURL: nil
        ),
        LearnTopic(
            id: UUID(uuidString: "6360039C-494D-49F5-90C3-F9FDEDAC5A58")!,
            tree: .social,
            title: "Being a good listener",
            summary: "Listening well is one of the easiest ways to feel closer to someone.",
            details: [
                "Put your phone away while the other person is talking.",
                "Ask a follow-up question about what they just said.",
                "You don’t need to fix anything. Being there is enough."
            ],
            tryThis: "In your next chat, ask one follow-up question.",
            minutes: 1,
            sourceName: nil,
            sourceURL: nil
        ),
        LearnTopic(
            id: UUID(uuidString: "A97BE211-7285-4714-B0DA-340BAF39C9A6")!,
            tree: .social,
            title: "Asking for help",
            summary: "Reaching out when things feel like a lot is a strength, not a weakness.",
            details: [
                "Start small: a friend, a classmate or someone you trust.",
                "You can say something simple, like “Can I talk to you about something?”",
                "Your uni also has support services you can contact."
            ],
            tryThis: "Save one person’s number you could message on a hard day.",
            minutes: 1,
            sourceName: nil,
            sourceURL: nil
        ),
    ]
}
