/// The harbor crew is preparing a lantern festival for the passengers they guided home.
/// Chapter starts are zero-based. Keep drill order stable for saved attempts and retries.
extension HarborLesson {
    static let bakery = HarborLesson(
        number: 3,
        title: "A twist of jam",
        blurb: "Use percentages and functions to fill the festival bakery’s orders.",
        ending: "The buns are boxed!",
        payoff: "A tiny paper kite came back with the empty baskets. The kite makers need a hand.",
        art: "HarborBakery",
        chapters: [
            StoryChapter(start: 0, speaker: "Pip", setting: "Jam counter", art: "HarborBakery",
                         skill: "Find a share", steps: [
                .init("Our market bags are here! We need a jam swirl on 30% of the 80 buns.",
                      "30% of 80", "Percent means out of 100. Here, all 80 buns are the whole."),
                .init("How much of the tray is that? Divide the percent by 100.",
                      "30 ÷ 100 = 0.30", "To find a share, multiply the whole by the decimal."),
                .init("Twenty-four swirls. I’ll put down the spoon now.",
                      "0.30 × 80 = 24", "Check with tenths. 10% of 80 is 8, so 30% is 3 × 8.")
            ]),
            StoryChapter(start: 3, speaker: "Finch", setting: "Cooling rack", art: "HarborBakery",
                         skill: "Use a function", steps: [
                .init("Six rolls per tray, plus two for the tasters. I wrote a rule for any number of trays.",
                      "f(t) = 6t + 2", "A function turns an input into one output. Here t counts trays and f(t) counts rolls."),
                .init("Three trays today. Put 3 wherever you see t.",
                      "f(3) = 6 × 3 + 2", "Keep the fixed 2. For a negative input, substitute with parentheses, as in (−2)² = 4."),
                .init("Twenty rolls! Has anyone picked the tasters yet?",
                      "f(3) = 18 + 2 = 20", "Evaluate powers first, then multiply, then add or subtract.")
            ]),
            StoryChapter(start: 6, speaker: "Dot", setting: "Order window", art: "HarborBakery",
                         skill: "Scale an order", steps: [
                .init("The kite makers just asked for 25% more than their order of 40 buns.",
                      "0.25 × 40 = 10", "Apply the rate to the original order. The result counts only the extra buns."),
                .init("Ten extra buns go in with the original forty.",
                      "40 + 10 = 50", "Keeping 100% and adding 25% gives 125% of the original."),
                .init("Let’s put that shortcut on the order pad.",
                      "g(x) = 1.25x", "For an increase, multiply by 1 plus the decimal rate. For a decrease, use 1 minus the rate.")
            ])
        ],
        drills: [
            .count("Percent", "Pip tops 25% of 32 buns with almond stars. How many stars are needed, one per bun?", 8,
                   "25% is one quarter. Divide 32 by 4 to get 8 stars."),
            .bank("sat-m-003"),
            .pair("Percent", "15% of a batch gets lemon glaze. Which two numbers represent that share?",
                  ["1.5", "15/100", "0.015", "0.15"], "BD",
                  "15% means 15 out of 100. Dividing 15 by 100 gives 0.15."),
            .choice("Functions", "Each tray holds 8 cookies. Finch adds 3 loose cookies per order. Which rule counts the cookies for t trays?",
                    ["8 + 3t", "11t", "8t + 3", "8(t + 3)"], "C",
                    "Only the 8 cookies per tray repeat. Add 3 once to get 8t + 3."),
            .order("Functions", "The oven timer follows f(t) = 4t + 1. Arrange the calculation of f(5) from substitution to result.",
                   ["20 + 1", "21", "4 × 5 + 1"], "CAB",
                   "Replace t with 5, multiply 4 × 5, then add 1. The timer reads 21."),
            .bank("sat-m-004"),
            .pair("Percent change", "The crew increases an order of 60 rolls by 20%. Which two expressions give the new total?",
                  ["1.2 × 60", "60 + 20", "60 + 0.2 × 60", "0.2 × 60"], "AC",
                  "The extra rolls are 0.2 × 60 = 12. Both 60 + 12 and 1.2 × 60 give 72."),
            .number("Percent change", "A final order of 48 buns grows by 25%. Each box holds 4 buns. How many full boxes leave for the kite workshop?", "15",
                    "The new order is 1.25 × 48 = 60 buns. Pack 60 ÷ 4 = 15 boxes.")
        ]
    )

    static let kites = HarborLesson(
        number: 4,
        title: "A tail for the sky",
        blurb: "Measure kite fabric and solve quadratics to get the festival banner airborne.",
        ending: "The kite catches the wind!",
        payoff: "The banner points straight to the fair. A crowd is already gathering at the gates.",
        art: "HarborKites",
        chapters: [
            StoryChapter(start: 0, speaker: "Finch", setting: "Cutting table", art: "HarborKites",
                         skill: "Measure a rectangle", steps: [
                .init("The bakery boxes have arrived. Help me trim this kite patch while everyone eats.",
                      "8 cm × 3 cm", "Ribbon runs around the outside. Fabric covers the inside."),
                .init("Two long edges, two short ones. Let’s cut enough ribbon to go around.",
                      "2(8 + 3) = 22 cm", "Perimeter adds all four sides. For a rectangle, double the sum of length and width."),
                .init("Now for the fabric. Three rows of eight little squares!",
                      "8 × 3 = 24 cm²", "Area multiplies length by width. Each square centimeter covers one square in the grid.")
            ]),
            StoryChapter(start: 3, speaker: "Dot", setting: "Pattern book", art: "HarborKites",
                         skill: "Find both roots", steps: [
                .init("Our pattern hides two spar lengths. Each length makes this expression zero.",
                      "x² − 7x + 10 = 0", "The solutions are called roots. Look for two numbers that multiply to 10 and add to −7."),
                .init("Negative two and negative five fit both clues.",
                      "(x − 2)(x − 5) = 0", "Multiply the factors back out to check. The middle terms are −2x and −5x."),
                .init("Either factor can be zero. We need both lengths for the frame.",
                      "x = 2 or x = 5", "Set each factor equal to zero. Solve x − 2 = 0 and x − 5 = 0 separately.")
            ]),
            StoryChapter(start: 6, speaker: "Pip", setting: "Banner bench", art: "HarborKites",
                         skill: "Choose a length", steps: [
                .init("The banner covers 24 square feet. It’s 2 feet longer than it is wide.",
                      "x(x + 2) = 24", "Let x be the width. Multiply it by the length x + 2 to match the area."),
                .init("Multiply out, then move 24 to the left so we can factor.",
                      "x² + 2x − 24 = 0", "The numbers 6 and −4 multiply to −24 and add to 2. The factors are (x + 6)(x − 4)."),
                .init("My ruler starts at zero, so only one of these roots works.",
                      "x = −6 or x = 4", "A width must be positive. At 4 feet wide and 6 feet long, the banner covers 24 square feet.")
            ])
        ],
        drills: [
            .choice("Geometry", "A ribbon goes once around a rectangular panel 9 cm long and 5 cm wide. How many centimeters of ribbon does it need?",
                    ["28", "45", "14", "23"], "A",
                    "There are two sides of each length. Add 9 + 5 + 9 + 5 = 28 cm."),
            .bank("sat-m-006"),
            .count("Geometry", "A rectangular sail uses 48 square patches. If each row has 8 patches, how many rows should Pip lay out?", 6,
                   "Rows × 8 = 48. Divide by 8 to get 6 rows."),
            .pair("Quadratics", "Which two spar lengths solve x² − 8x + 15 = 0?",
                  ["−5", "3", "5", "−3"], "BC",
                  "Factor as (x − 3)(x − 5) = 0. The two factors become zero at 3 and 5."),
            .bank("sat-m-005"),
            .number("Quadratics", "A kite pattern gives (x − 8)(x + 3) = 0. What is the sum of the two roots?", "5",
                    "The roots are 8 and −3. Their sum is 8 + (−3) = 5."),
            .order("Quadratic models", "Start with the area model for a 20 cm² patch. Arrange the steps to find its positive width.",
                   ["(x + 5)(x − 4) = 0", "x(x + 1) = 20", "x = 4", "x² + x − 20 = 0"], "BDAC",
                   "Expand the area model and subtract 20. Factor, then reject the negative width −5."),
            .number("Quadratic models", "The festival banner is 3 feet longer than it is wide. Its area is 54 square feet. What is its width in feet?", "6",
                    "Solve x(x + 3) = 54. Factoring gives (x + 9)(x − 6) = 0. Only 6 feet works, and 6 × 9 = 54.")
        ]
    )

    static let fair = HarborLesson(
        number: 5,
        title: "The crowd below",
        blurb: "Use means and percentages to plan for the crowds under the kite.",
        ending: "The seats are set!",
        payoff: "The festival crew has room for everyone. The lanterns are still across the bay, and the ferry is waiting.",
        art: "HarborFair",
        chapters: [
            StoryChapter(start: 0, speaker: "Dot", setting: "Fair entrance", art: "HarborFair",
                         skill: "Find the mean", steps: [
                .init("Look below our kite! The three gates have lines of 6, 8 and 10 people.",
                      "6 + 8 + 10 = 24", "To find the mean, start by adding every value. That gives the total."),
                .init("What if all three lines were the same length?",
                      "24 ÷ 3 = 8", "Divide the total by the number of values. The mean is 8 people per gate."),
                .init("We can work backward too. Three lines averaging eight tell us the total.",
                      "3 × 8 = 24", "Multiply the mean by the count. To find a missing value, subtract the known values from that total.")
            ]),
            StoryChapter(start: 3, speaker: "Pip", setting: "Ticket booth", art: "HarborFair",
                         skill: "Turn a part into a percent", steps: [
                .init("Of the first 40 people, 12 bought a kite pin. What percent is that?",
                      "12 ÷ 40", "The part goes on top of the fraction. The whole group goes on the bottom."),
                .init("Twelve out of forty is three out of ten.",
                      "12/40 = 3/10 = 0.3", "Divide the part by the whole to get a decimal."),
                .init("I’ll put that share on the booth sign.",
                      "0.3 × 100 = 30%", "A percentage describes the same share out of 100. Check that 30% of 40 is 12.")
            ]),
            StoryChapter(start: 6, speaker: "Finch", setting: "Seating tent", art: "HarborFair",
                         skill: "Combine two groups", steps: [
                .init("Five of 10 guests at one gate want seats. At the other gate, it’s 5 of 40.",
                      "5 + 5 = 10", "Add the people who want seats. The two gates have different numbers of guests."),
                .init("The smaller gate has a higher share. Let’s give every person the same weight.",
                      "10 + 40 = 50", "Count all the guests. Averaging the gate percentages directly would give the small group too much weight."),
                .init("Ten seats for fifty guests. That’s one in five.",
                      "10/50 = 20%", "Divide the combined part by the combined whole, then multiply by 100.")
            ])
        ],
        drills: [
            .number("Mean", "At noon the three ticket lines hold 7, 12 and 14 people. What is the mean line length?", "11",
                    "Add 7 + 12 + 14 = 33. Divide by the 3 lines to get a mean of 11 people."),
            .bank("sat-m-007"),
            .order("Mean", "Four gates average 9 guests. Three gates have 8, 7 and 11. Start with the total for all gates, then find the missing count.",
                   ["36 − (8 + 7 + 11)", "4 × 9 = 36", "10 guests"], "BAC",
                   "Four gates averaging 9 have 36 people. The known counts add to 26, leaving 36 − 26 = 10."),
            .bank("sat-m-008"),
            .pair("Percent", "18 of the 24 volunteers wear gold badges. Which two labels show this share?",
                  ["3/4", "0.075", "25%", "75%"], "AD",
                  "Divide 18 and 24 by 6 to get 3/4. That’s 0.75, or 75%."),
            .count("Percent", "At the kite stall, 20% of 40 visitors join the parade. How many visitors join?", 8,
                   "20% is one fifth. One fifth of 40 is 8 visitors."),
            .choice("Combined percentages", "At two booths, 6 of 10 and 9 of 30 guests request seats. Which fraction gives the combined share?",
                    ["15/30", "15/40", "6/40", "9/40"], "B",
                    "Add both seat requests and both guest counts. The result is (6 + 9)/(10 + 30) = 15/40."),
            .number("Combined percentages", "At two gates, 8 of 40 and 36 of 60 guests need seats. What percent of the combined group needs seats? Enter a number.", "44",
                    "There are 8 + 36 = 44 requests among 40 + 60 = 100 people. The combined share is 44%.")
        ]
    )

    static let ferry = HarborLesson(
        number: 6,
        title: "The lantern run",
        blurb: "Solve systems and use rates to bring the festival lanterns across the bay.",
        ending: "The lanterns reach the pier!",
        payoff: "Dot has the lighthouse keeper’s map. Two marks show where the lantern parade begins and ends.",
        art: "HarborFerry",
        chapters: [
            StoryChapter(start: 0, speaker: "Pip", setting: "Cargo deck", art: "HarborFerry",
                         skill: "Solve two equations", steps: [
                .init("Six crates hold nine lanterns. Small crates hold one each. Large crates hold two.",
                      "s + b = 6", "Let s count small crates and b count big ones. This equation counts the crates."),
                .init("Count the lanterns next. A big crate counts twice this time.",
                      "s + 2b = 9", "Both equations must describe the same load. Subtract the crate equation from the lantern equation."),
                .init("The small crates cancel. Three big crates and three small ones!",
                      "b = 9 − 6 = 3", "Put b = 3 into s + b = 6. Then s = 3. You can also add equations when the terms have opposite signs.")
            ]),
            StoryChapter(start: 3, speaker: "Finch", setting: "Wheelhouse", art: "HarborFerry",
                         skill: "Connect speed and time", steps: [
                .init("We’ve cast off! Yesterday the ferry covered 18 miles in an hour and a half.",
                      "1 h 30 min = 1.5 h", "Divide minutes by 60 to turn them into hours. Keep time units consistent throughout."),
                .init("How far did we travel per hour on average?",
                      "18 ÷ 1.5 = 12 mph", "Average speed is total distance divided by total travel time."),
                .init("Now I can check our log in the other direction.",
                      "12 × 1.5 = 18 miles", "Speed times time gives distance. To find time, divide distance by speed.")
            ]),
            StoryChapter(start: 6, speaker: "Dot", setting: "Channel crossing", art: "HarborFerry",
                         skill: "Account for the current", steps: [
                .init("The current helps us one way and slows us the other. Let’s find our speed in still water.",
                      "v + c = 14", "Let v be the ferry’s steady speed in still water and c the current speed, both in mph."),
                .init("Coming back at the same engine setting, the current works against us.",
                      "v − c = 10", "Add the two equations. The +c and −c cancel, leaving twice the still-water speed."),
                .init("Twelve miles per hour in still water. The current adds or takes away two.",
                      "2v = 24 → v = 12", "Substitute 12 into 12 + c = 14. The current is 2 mph.")
            ])
        ],
        drills: [
            .pair("Systems of equations", "Eight crates carry 13 lanterns. There are s small crates holding 1 each and b big crates holding 2 each. Pick both equations.",
                  ["2s + b = 13", "s + 2b = 13", "s + b = 8", "s + b = 13"], "BC",
                  "Count all crates once for s + b = 8. Count two lanterns per big crate for s + 2b = 13."),
            .count("Systems of equations", "Ten crates hold 16 lanterns. Each small crate holds 1 and each big one holds 2. How many big crates are there?", 6,
                   "Ten small crates would hold 10 lanterns. Each big crate adds one extra, so 16 − 10 = 6 big crates."),
            .bank("sat-m-009"),
            .choice("Rates", "The ferry covers 9 miles in 45 minutes. Which calculation gives its average speed in miles per hour?",
                    ["9 ÷ 45", "9 × 0.75", "0.75 ÷ 9", "9 ÷ 0.75"], "D",
                    "45 minutes is 45/60 = 0.75 hour. Divide 9 miles by 0.75 hour to get 12 mph."),
            .bank("sat-m-010"),
            .number("Rates", "At a steady 12 mph, how many minutes will the ferry take to cover the last 3 miles?", "15",
                    "Time is distance divided by speed. 3 ÷ 12 = 0.25 hour, or 0.25 × 60 = 15 minutes."),
            .order("Rate systems", "We go 16 mph with the current and 12 mph against it. Order the steps to find our speed v in still water.",
                   ["2v = 28", "v = 14", "v + c + v − c = 28"], "CAB",
                   "Add the speeds to cancel the current. Divide 28 by 2 to get 14 mph."),
            .number("Rate systems", "At the same engine setting, we go 18 mph downstream and 12 mph upstream. What is the current speed in mph?", "3",
                    "Subtract v − c = 12 from v + c = 18. That gives 2c = 6, so the current is 3 mph.")
        ]
    )

    static let festival = HarborLesson(
        number: 7,
        title: "A ring of lights",
        blurb: "Use circles and absolute value to mark the lantern parade route.",
        ending: "The harbor lights up!",
        payoff: "The same ferry you guided home sails past the glowing parade. Up on the cliff, the lighthouse answers with a flash.",
        art: "HarborFestival",
        chapters: [
            StoryChapter(start: 0, speaker: "Dot", setting: "Keeper’s map", art: "HarborFestival",
                         skill: "Read a circle", steps: [
                .init("The lanterns are here! The keeper marked a ring around the lighthouse on this map.",
                      "(x − 3)² + (y + 2)² = 25", "A circle’s equation gives its center and radius. Each squared term measures a coordinate difference."),
                .init("Find the numbers that make each difference zero. Watch that plus sign.",
                      "Center (3, −2)", "Use x = 3 and y = −2. Then 3 − 3 and −2 + 2 both equal zero."),
                .init("Every point on the ring is five steps from the lighthouse.",
                      "r² = 25 → r = 5", "The right side is the radius squared. Take the positive square root to find the radius.")
            ]),
            StoryChapter(start: 3, speaker: "Finch", setting: "Lantern posts", art: "HarborFestival",
                         skill: "Measure distance", steps: [
                .init("Two lantern posts stand five steps from marker 2, one on each side.",
                      "|x − 2| = 5", "Absolute value measures distance. The difference inside the bars can be positive or negative."),
                .init("Walk five steps to the right for the first post.",
                      "x − 2 = 5 → x = 7", "Add 2 to both sides. The right post is at 7."),
                .init("Turn around at marker 2. Five steps left takes us past zero!",
                      "x − 2 = −5 → x = −3", "Add 2 again. Both −3 and 7 are exactly five steps from 2.")
            ]),
            StoryChapter(start: 6, speaker: "Pip", setting: "Parade route", art: "HarborFestival",
                         skill: "Find the crossing points", steps: [
                .init("The parade follows the pier at y = 0. Where does the first ring cross the pier?",
                      "(x − 2)² + (y − 3)² = 25", "Set y to 0 for every point on the pier. The second term becomes (0 − 3)² = 9."),
                .init("Subtract those nine units from both sides.",
                      "(x − 2)² = 16", "A number with square 16 can be 4 or −4. That means the distance from 2 is 4."),
                .init("Put a lantern at each crossing. How far apart are they?",
                      "x = 2 ± 4", "The crossings are −2 and 6. Their distance is 6 − (−2) = 8 steps.")
            ])
        ],
        drills: [
            .choice("Circles", "The keeper marked (x + 4)² + (y − 1)² = 36. Where is the center of this ring?",
                    ["(4, 1)", "(−4, −1)", "(4, −1)", "(−4, 1)"], "D",
                    "Set x + 4 and y − 1 equal to zero separately. The center is (−4, 1)."),
            .bank("sat-m-011"),
            .count("Circles", "A ring has equation x² + y² = 81. Pip carries one lantern for each unit of radius. How many lanterns should Pip carry?", 9,
                   "The radius squared is 81. Its positive square root is 9, so Pip carries 9 lanterns."),
            .pair("Absolute value", "Choose both posts 7 steps from marker 4. Their positions satisfy |x − 4| = 7.",
                  ["−3", "3", "−11", "11"], "AD",
                  "Subtract 7 from 4 to find −3. Add 7 to 4 to find 11. Each post is 7 steps away."),
            .order("Absolute value", "For |x + 1| = 6, find the post to the left of −1. Arrange the steps from choosing the negative difference to solving.",
                   ["x = −7", "x + 1 = −6", "x = −6 − 1"], "BCA",
                   "The left post has a negative difference. Set x + 1 = −6, then subtract 1 to get −7."),
            .bank("sat-m-012"),
            .pair("Circle intersections", "The pier follows y = 0. Which two x values lie on both the pier and the ring (x + 2)² + (y − 3)² = 25?",
                  ["2", "6", "−6", "−2"], "AC",
                  "Set y = 0 and subtract 9. Then (x + 2)² = 16, so x = −2 ± 4. The crossings are −6 and 2."),
            .number("Circle intersections", "The final ring is (x − 4)² + (y − 5)² = 169. The parade runs between the two crossings on y = 0. How many units long is the route?", "24",
                    "At y = 0, (x − 4)² = 169 − 25 = 144. The crossings are 4 − 12 = −8 and 4 + 12 = 16. Their distance is 16 − (−8) = 24.")
        ]
    )
}
