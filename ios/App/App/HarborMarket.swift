import Foundation

/// Each conversation leads to a physical stop. Keep the dialogue visible until
/// the learner taps the object, and use the same cast for its worked example.
struct MarketStop {
    let target, opener, reply, takeaway: String
    let pipFirst: Bool

    init(_ target: String, _ opener: String, _ reply: String, _ takeaway: String, pipFirst: Bool = true) {
        self.target = target
        self.opener = opener
        self.reply = reply
        self.takeaway = takeaway
        self.pipFirst = pipFirst
    }

    static let all = [
        MarketStop("Apples", "The ferry made it! Let’s bake something for the lantern festival.",
                   "I’m in! The baker needs nine apples. How many are already in our cart?",
                   "Six more apples! Good thing we checked the cart first."),
        MarketStop("Oranges", "Orange rolls too? That sign says $14. That’s a lot for one bag.",
                   "Wait, Pip. That price includes three bags and a delivery fee.",
                   "Just $4 for one bag. Let’s take one and carry it ourselves."),
        MarketStop("Scale", "Pip, the scale says $1 and there’s nothing on it!",
                   "That’s the box fee. Let’s see how the price changes as we add fruit.",
                   "Each kilo adds $2. The box only gets counted once.", pipFirst: false),
        MarketStop("Jam", "This jam stand charges for a returnable crate. How do we find the price of just one jar?",
                   "Compare two orders. The difference makes the crate fee disappear.",
                   "Two dollars per jar. We’ll take one and use our own bag."),
        MarketStop("Honey", "The little jar is only $4. Does that make it the best deal?",
                   "Let’s compare the cost of one scoop from each jar. Same amount, fair test.",
                   "The baker needs two scoops. The $4 jar is just the right size.", pipFirst: false),
        MarketStop("Bread", "I’m hungry. Is that really $19 for bread?",
                   "That’s three loaves plus a $4 tin. Let’s work out the price of one loaf.",
                   "One loaf for $5. We can skip the tin. Now where’s Dot?"),
        MarketStop("Receipt", "Pip! I saved you a spot. Want to check the bill before we pay?",
                   "Yes! I almost counted a crate we didn’t buy. Let’s use the receipt.",
                   "That’s $21 for the five things we’re taking to the bakery.", pipFirst: false),
        MarketStop("Register", "I’ve got $30, Dot. Is that enough for the bill?",
                   "It is! Let’s find the change. We can check by adding it back to the bill.",
                   "Nine dollars left. Off to the bakery before Pip eats the bread!")
    ]
}

extension HarborLesson {
    static let market = HarborLesson(
        number: 2, title: "Harbor Market",
        blurb: "Shop with Pip and Finch. Use linear equations and slope to check the festival bill.",
        ending: "Groceries packed!",
        payoff: "Dot puts the $9 change in Pip’s pocket. The baker is waiting for the jam, and the first tray is already in the oven.",
        art: "", chapters: [
            StoryChapter(start: 0, speaker: "Pip", setting: "Produce aisle", art: "", skill: "Find the missing amount", steps: [
                .init("Finch, suppose a pie needs 7 pears and I already have 2 at home. Do I buy 7?",
                      "2 + x = 7", "Use x for the number to buy. What you have plus what you buy must equal the total."),
                .init("Only if you want a very big pie! Take the 2 we have off both sides.",
                      "2 + x − 2 = 7 − 2", "The 2 and −2 cancel. The other side tells us how many more to buy."),
                .init("Five pears to buy. Two plus five makes seven! Now let’s count the apples.",
                      "x = 5", "For a group price, remove any fixed fee first, then divide by the number of groups.")
            ]),
            StoryChapter(start: 3, speaker: "Finch", setting: "Pantry aisle", art: "", skill: "Read a unit price", steps: [
                .init("Two jars cost $8 with the crate. Five cost $17. What does one extra jar cost?",
                      "(2, 8)    (5, 17)", "Each point shows a jar count and its total cost. The crate costs the same in both orders."),
                .init("That’s $9 more for 3 more jars. Do I divide the dollars by the jars?",
                      "17 − 8 = 9    5 − 2 = 3", "The change in price is the rise. The change in quantity is the run."),
                .init("Exactly, Pip! Slope tells us the cost of one extra jar.",
                      "rise ÷ run = 9 ÷ 3 = 3", "Each extra jar costs $3. If there’s no fixed fee, divide the price by the quantity.")
            ]),
            StoryChapter(start: 6, speaker: "Dot", setting: "Checkout", art: "", skill: "Balance a bill", steps: [
                .init("A customer has $12. They buy two $3 rolls and a $2 juice. What do we total first?",
                      "2 × $3 + $2", "Multiply each price by its quantity. Add the costs of the different items."),
                .init("That makes $8. The bill plus the change has to equal the money they gave us!",
                      "$8 + x = $12", "Subtract the bill from the amount paid to find the missing change."),
                .init("Four dollars back. Now let’s do the same check with our groceries.",
                      "$12 − $8 = $4", "Add the change back to the bill to check. $8 + $4 = $12.")
            ])
        ], drills: [
            .count("Apples", "The baker needs 9 apples. There are 3 in the cart. How many more should Pip add?", 6,
                   "Solve 3 + x = 9. Subtract 3 from 9 to get 6 more apples. The 3 from home and 6 new ones make 9."),
            .number("Orange bags", "Three equal bags cost $14 with a $2 delivery fee. How many dollars does one bag cost without delivery?", "4",
                    "Take away the fixed fee. $14 − $2 = $12 for three bags. Divide by 3 to get $4 for one bag."),
            .pair("Scale readings", "The scale adds a $1 box fee to $2 per kilo. Which two readings are possible?",
                  ["1 kg for $3", "2 kg for $4", "3 kg for $7", "4 kg for $10"], "AC",
                  "For k kilos, price = 1 + 2k. At 1 kilo the price is $3. At 3 kilos it’s $7. The other prices should be $5 and $9."),
            .bank("sat-m-002"),
            .order("Honey prices", "Sort the jars from lowest to highest cost per scoop.",
                   ["2 scoops for $4", "3 scoops for $9", "5 scoops for $5"], "CAB",
                   "Divide price by scoops. The 5-scoop jar costs $1 per scoop, the 2-scoop jar costs $2 per scoop, and the 3-scoop jar costs $3 per scoop."),
            .bank("sat-m-001"),
            .choice("Receipt", "Six new apples cost $1 each. Oranges cost $4, jam $2, honey $4 and bread $5. What’s the total?",
                    ["$16", "$21", "$24", "$25"], "B",
                    "Pay for the 6 new apples. Add $6 + $4 + $2 + $4 + $5 to get $21. The 3 apples from home cost nothing today."),
            .number("Change", "Pip hands Dot $30 for a $21 bill. How many dollars should Dot give back?", "9",
                    "Solve 21 + x = 30. Subtract 21 to get 9. Check by adding the $9 change to the $21 bill.")
        ])
}
