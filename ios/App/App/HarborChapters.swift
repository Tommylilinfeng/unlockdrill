/// The harbor crew is preparing a lantern festival for the passengers they guided home.
/// Chapter starts are zero-based. Keep drill order stable for saved attempts and retries.
extension HarborLesson {
    static let bakery = HarborLesson(
        number: 3,
        title: "A twist of jam",
        blurb: "Use percentages and functions to fill the festival bakery’s orders.",
        ending: "The buns are boxed!",
        payoff: "A tiny paper kite flutters out of the basket. There’s a note tucked under its wing.",
        art: "HarborBakery",
        chapters: [
            StoryChapter(start: 0, speaker: "Pip", setting: "Jam counter", art: "HarborBakery",
                         skill: "Find a share", steps: [
                .init("Let’s try the jam swirls first. What’s 30% of 80 buns, Finch?",
                      "30% of 80", "Percent means out of 100. Here, all 80 buns are the whole."),
                .init("Think in tenths, Pip. Thirty percent covers three of our ten trays.",
                      "30 ÷ 100 = 0.30", "To find a share, multiply the whole by the decimal."),
                .init("Eight per tray makes 24 swirls. Now for the almond stars!",
                      "0.30 × 80 = 24", "Check with tenths. 10% of 80 is 8, so 30% is 3 × 8.")
            ]),
            StoryChapter(start: 3, speaker: "Finch", setting: "Cooling rack", art: "HarborBakery",
                         skill: "Use a function", steps: [
                .init("Six rolls per tray and two for tasters. What changes with each tray, Pip?",
                      "f(t) = 6t + 2", "A function turns an input into one output. Here t counts trays and f(t) counts rolls."),
                .init("The six repeats. With three trays, do I still add the two just once?",
                      "f(3) = 6 × 3 + 2", "Keep the fixed 2. For a negative input, substitute with parentheses, as in (−2)² = 4."),
                .init("Exactly. Eighteen plus two makes twenty. Want to be a taster?",
                      "f(3) = 18 + 2 = 20", "Evaluate powers first, then multiply, then add or subtract.")
            ]),
            StoryChapter(start: 6, speaker: "Dot", setting: "Order window", art: "HarborBakery",
                         skill: "Scale an order", steps: [
                .init("Pip, they want 25% more than 40 buns. How many extra is that?",
                      "0.25 × 40 = 10", "Apply the rate to the original order. The result counts only the extra buns."),
                .init("A quarter of 40 is ten. That’s 50 buns altogether. Is there a shortcut?",
                      "40 + 10 = 50", "Keeping 100% and adding 25% gives 125% of the original."),
                .init("Yes. Multiply by 1.25 to keep the whole order and add a quarter.",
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
        payoff: "The banner points straight to the fair. Below the bright star patch, a crowd gathers at the gates.",
        art: "HarborKites",
        chapters: [
            StoryChapter(start: 0, speaker: "Finch", setting: "Cutting table", art: "HarborKites",
                         skill: "Measure a rectangle", steps: [
                .init("The ribbon goes around this little patch. What should we measure?",
                      "8 cm × 3 cm", "Ribbon runs around the outside. Fabric covers the inside."),
                .init("Every edge. Two eights and two threes make 22 centimeters. And the fabric?",
                      "2(8 + 3) = 22 cm", "Perimeter adds all four sides. For a rectangle, double the sum of length and width."),
                .init("Count the squares inside. Three rows of eight make 24 square centimeters.",
                      "8 × 3 = 24 cm²", "Area multiplies length by width. Each square centimeter covers one square in the grid.")
            ]),
            StoryChapter(start: 3, speaker: "Dot", setting: "Pattern book", art: "HarborKites",
                         skill: "Find both roots", steps: [
                .init("Let’s practice, Finch. Which two numbers multiply to ten and add to minus seven?",
                      "x² − 7x + 10 = 0", "The solutions are called roots. Look for two numbers that multiply to 10 and add to −7."),
                .init("Minus two and minus five. See how each one fits into a factor?",
                      "(x − 2)(x − 5) = 0", "Multiply the factors back out to check. The middle terms are −2x and −5x."),
                .init("So either two or five makes a factor zero. Those are our two roots!",
                      "x = 2 or x = 5", "Set each factor equal to zero. Solve x − 2 = 0 and x − 5 = 0 separately.")
            ]),
            StoryChapter(start: 6, speaker: "Pip", setting: "Banner bench", art: "HarborKites",
                         skill: "Choose a length", steps: [
                .init("Here’s a practice banner. It’s two feet longer than it is wide. Where do I start?",
                      "x(x + 2) = 24", "Let x be the width. Multiply it by the length x + 2 to match the area."),
                .init("Multiply the sides, Pip. Now move the area to the left and factor.",
                      "x² + 2x − 24 = 0", "The numbers 6 and −4 multiply to −24 and add to 2. The factors are (x + 6)(x − 4)."),
                .init("Minus six feet wide? That won’t work. Four feet by six it is.",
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
        payoff: "The lanterns are still across the bay. The crew boards the ferry, and Pip tucks the keeper’s parcel safely away.",
        art: "HarborFair",
        chapters: [
            StoryChapter(start: 0, speaker: "Dot", setting: "Fair entrance", art: "HarborFair",
                         skill: "Find the mean", steps: [
                .init("Look at those lines, Finch. Six, eight and ten people. How many altogether?",
                      "6 + 8 + 10 = 24", "To find the mean, start by adding every value. That gives the total."),
                .init("Twenty-four. If we split them evenly, each gate gets eight. Can we check?",
                      "24 ÷ 3 = 8", "Divide the total by the number of values. The mean is 8 people per gate."),
                .init("Sure. Three lines of eight give us all 24 people back.",
                      "3 × 8 = 24", "Multiply the mean by the count. To find a missing value, subtract the known values from that total.")
            ]),
            StoryChapter(start: 3, speaker: "Pip", setting: "Ticket booth", art: "HarborFair",
                         skill: "Turn a part into a percent", steps: [
                .init("Twelve of our first 40 visitors bought a pin. Which number goes on top?",
                      "12 ÷ 40", "The part goes on top of the fraction. The whole group goes on the bottom."),
                .init("The twelve buyers. That’s three in ten. What percent is that, Pip?",
                      "12/40 = 3/10 = 0.3", "Divide the part by the whole to get a decimal."),
                .init("Thirty out of a hundred. That’s 30%. Let’s check the next group!",
                      "0.3 × 100 = 30%", "A percentage describes the same share out of 100. Check that 30% of 40 is 12.")
            ]),
            StoryChapter(start: 6, speaker: "Finch", setting: "Seating tent", art: "HarborFair",
                         skill: "Combine two groups", steps: [
                .init("Dot, five people asked for seats at each gate. Is that the same share?",
                      "5 + 5 = 10", "Add the people who want seats. The two gates have different numbers of guests."),
                .init("Check the crowds. One gate had ten guests and the other had forty.",
                      "10 + 40 = 50", "Count all the guests. Averaging the gate percentages directly would give the small group too much weight."),
                .init("So we need ten seats for fifty guests. One in five is 20%.",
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
        payoff: "Dot unfolds the keeper’s map. Rings of light will guide the parade all the way to the lighthouse.",
        art: "HarborFerry",
        chapters: [
            StoryChapter(start: 0, speaker: "Pip", setting: "Cargo deck", art: "HarborFerry",
                         skill: "Solve two equations", steps: [
                .init("Dot, say we pack nine lanterns in six crates. What does this line count?",
                      "s + b = 6", "Let s count small crates and b count big ones. This equation counts the crates."),
                .init("Crates. Now count lights. Each big crate holds two. What if we subtract?",
                      "s + 2b = 9", "Both equations must describe the same load. Subtract the crate equation from the lantern equation."),
                .init("The small crates cancel! That leaves three big crates and three small ones.",
                      "b = 9 − 6 = 3", "Put b = 3 into s + b = 6. Then s = 3. You can also add equations when the terms have opposite signs.")
            ]),
            StoryChapter(start: 3, speaker: "Finch", setting: "Wheelhouse", art: "HarborFerry",
                         skill: "Connect speed and time", steps: [
                .init("Yesterday’s run took an hour and thirty minutes. How many hours is that?",
                      "1 h 30 min = 1.5 h", "Divide minutes by 60 to turn them into hours. Keep time units consistent throughout."),
                .init("One and a half. If we went 18 miles, that’s twelve miles an hour, right?",
                      "18 ÷ 1.5 = 12 mph", "Average speed is total distance divided by total travel time."),
                .init("Right, Pip. Twelve miles in an hour, six more in half an hour. Eighteen!",
                      "12 × 1.5 = 18 miles", "Speed times time gives distance. To find time, divide distance by speed.")
            ]),
            StoryChapter(start: 6, speaker: "Dot", setting: "Channel crossing", art: "HarborFerry",
                         skill: "Account for the current", steps: [
                .init("Pip, we went fourteen miles an hour with the tide. How about the way back?",
                      "v + c = 14", "Let v be the ferry’s steady speed in still water and c the current speed, both in mph."),
                .init("Ten, with the same engine setting. If we add the speeds, the tide cancels!",
                      "v − c = 10", "Add the two equations. The +c and −c cancel, leaving twice the still-water speed."),
                .init("That leaves twice the boat’s speed. Half of 24 is twelve miles an hour.",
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
        payoff: "The keeper shares the star bun as the ferry you guided home sails past. The lanterns glow, and the lighthouse answers with a flash.",
        art: "HarborFestival",
        chapters: [
            StoryChapter(start: 0, speaker: "Dot", setting: "Keeper’s map", art: "HarborFestival",
                         skill: "Read a circle", steps: [
                .init("Pip, let’s try the ring around the lighthouse. Which point is the center?",
                      "(x − 3)² + (y + 2)² = 25", "A circle’s equation gives its center and radius. Each squared term measures a coordinate difference."),
                .init("Three right and two down. Both differences vanish. How big is the ring?",
                      "Center (3, −2)", "Use x = 3 and y = −2. Then 3 − 3 and −2 + 2 both equal zero."),
                .init("Five units. The radius squared is 25, so the radius is five.",
                      "r² = 25 → r = 5", "The right side is the radius squared. Take the positive square root to find the radius.")
            ]),
            StoryChapter(start: 3, speaker: "Finch", setting: "Lantern posts", art: "HarborFestival",
                         skill: "Measure distance", steps: [
                .init("Dot, take five steps from marker two. Where do you end up?",
                      "|x − 2| = 5", "Absolute value measures distance. The difference inside the bars can be positive or negative."),
                .init("I went right and landed on seven. What if I’d gone left instead?",
                      "x − 2 = 5 → x = 7", "Add 2 to both sides. The right post is at 7."),
                .init("Back to two, then five steps left. Minus three! Same distance either way.",
                      "x − 2 = −5 → x = −3", "Add 2 again. Both −3 and 7 are exactly five steps from 2.")
            ]),
            StoryChapter(start: 6, speaker: "Pip", setting: "Parade route", art: "HarborFestival",
                         skill: "Find the crossing points", steps: [
                .init("Dot, the pier runs along the line where y is zero. Can we use that?",
                      "(x − 2)² + (y − 3)² = 25", "Set y to 0 for every point on the pier. The second term becomes (0 − 3)² = 9."),
                .init("Yes. The square of minus three is nine. Take nine off both sides.",
                      "(x − 2)² = 16", "A number with square 16 can be 4 or −4. That means the distance from 2 is 4."),
                .init("Sixteen left! The crossings are four steps either side of two. Eight apart!",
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

// The opening pair shares a task before the learner answers. Only reveal the
// outcome in the first speaker’s final line, after the answer is checked.
extension HarborLesson {
    static let conversations: [Int: [StoryExchange]] = [
        3: [
            .init("Stars", "Pip", "The jam made it! Can we save a star bun for the lighthouse keeper?",
                  "Finch", "One for the keeper. How many almond stars do we need for the whole batch?",
                  "Eight stars. I’ll wrap the bun with the wonkiest star."),
            .init("Apples", "Dot", "Pip, are you peeling all 250 apples in the storeroom?",
                  "Pip", "Just the 40% for the filling. Please say you’ll help.",
                  "A hundred to peel. Pass me an apron, Pip."),
            .init("Glaze", "Finch", "Two labels fell off the lemon glaze. Which ones mean 15%?",
                  "Dot", "Write the share as a fraction and a decimal. I’ll find the tape.",
                  "15 over 100 and 0.15. Now I’ve got lemon on my pencil."),
            .init("Cookies", "Finch", "Pip, why are there three cookies in your pocket?",
                  "Pip", "They’re the extras for this order! Can we put them in your tray rule?",
                  "Eight per tray, plus three per order. I’ll take those back."),
            .init("Timer", "Pip", "The timer’s flashing. Did you press the buttons in order?",
                  "Dot", "I might have added first. Let’s follow the baker’s rule one step at a time.",
                  "It reads 21. I’ll set it before the next tray goes in."),
            .init("Dial", "Dot", "The cooler dial is at minus two. Where do I put the minus sign?",
                  "Finch", "Tuck it inside the parentheses with the two. Then square the whole thing.",
                  "Five on the display. In goes the lemon glaze."),
            .init("Order", "Dot", "A bigger order from the kite makers! Is this slip for the extras?",
                  "Pip", "They want the whole order on it. Can we show the total two ways?",
                  "I get 72 rolls both ways. That’s a big kite crew."),
            .init("Boxes", "Pip", "One last bun order grew while I was folding boxes.",
                  "Finch", "Count the extra buns first. I’ll pack four to a box.",
                  "Fifteen boxes. I’ll carry the basket with the star bun.")
        ],
        4: [
            .init("Ribbon", "Finch", "The tiny kite has a note! They need help with the parade banner.",
                  "Pip", "I’ve got ribbon from the bun boxes. Will it go all the way around?",
                  "Twenty-eight centimeters. Just enough for the trim."),
            .init("Fabric", "Dot", "The next panel has more trim. How much cloth goes inside it?",
                  "Finch", "Sketch the rectangle. A long edge uses twice the ribbon of a short one.",
                  "Fifty square units. I’ll trace that on the cloth."),
            .init("Patches", "Pip", "I keep losing count of the patches when the wind blows.",
                  "Dot", "Pin down one row of eight. How many rows will use them all?",
                  "Six rows. Could you sit on that corner, Dot?"),
            .init("Frame", "Dot", "Finch, did the lengths rub off these two frame sticks?",
                  "Finch", "Only the chalk did. We can get both lengths from the pattern book.",
                  "Three and five. I’m writing those on the sticks in ink."),
            .init("Ruler", "Finch", "The tail needs two more pieces. How long a strip do I cut?",
                  "Pip", "Find both roots on the plan. I’ll mark them end to end.",
                  "Five units altogether. Hold that end still, Pip."),
            .init("Pattern", "Pip", "This pattern has a negative root. Do I throw it away?",
                  "Dot", "We’re adding both roots this time. Keep the sign when you add.",
                  "Eight and minus three make five. That sign matters!"),
            .init("Patch", "Pip", "A hole in the banner! My star bun would fit right there.",
                  "Finch", "Keep the bun. We’ll sew on a star patch. What width should we cut?",
                  "Four centimeters. That star’s a pretty good likeness."),
            .init("Banner", "Finch", "One last check before we hoist it. How wide is the banner?",
                  "Pip", "I’ll hold the short edge. Can you use the area to check my measurement?",
                  "Six feet wide. Let go, Pip! Look where it’s pointing.")
        ],
        5: [
            .init("Tickets", "Dot", "I can see our star from the ticket line. How long are the other lines?",
                  "Finch", "They’re all different. What if we spread everyone out evenly?",
                  "Eleven at each gate. I’ll ask who wants to switch lines."),
            .init("Gates", "Pip", "Four gates just opened. Do we always divide by three?",
                  "Dot", "Count the gates again. Each one gets an equal share of the total.",
                  "Nine per gate this time. Here come the kite makers!"),
            .init("Tally", "Finch", "The wind took my last tally sheet. I’ve still got the average!",
                  "Dot", "Work backward. Find the total, then take away the three counts we know.",
                  "Ten at the missing gate. This time I’ll use a clip."),
            .init("Pins", "Pip", "Look, Finch! They made a pin of our kite. How popular is it?",
                  "Finch", "Let’s compare pin buyers with everyone who stopped here.",
                  "A quarter of them! I’ll put mine on the keeper’s parcel."),
            .init("Badges", "Dot", "Pip, that shiny pin won’t get us into the volunteer tent.",
                  "Pip", "We need gold badges! What share of the volunteers have one?",
                  "Three quarters. I see a volunteer waving us over."),
            .init("Parade", "Finch", "They need a flag for each visitor joining the parade.",
                  "Pip", "How many people is that? I’ll get the flags out of the basket.",
                  "Eight flags. The one with the star goes at the front."),
            .init("Seats", "Finch", "Both booths sent seat requests. Can I just average the percentages?",
                  "Dot", "One booth saw more people. Let’s count each guest once.",
                  "Fifteen out of forty. I’ll start unfolding chairs."),
            .init("Tent", "Pip", "The tent crew needs one percentage for both gates. Can you help?",
                  "Dot", "I’ll count everyone coming in. You count the people who need chairs.",
                  "Forty-four percent. Dot, where are the lanterns for those empty hooks?")
        ],
        6: [
            .init("Cargo", "Pip", "The lanterns are on the far pier! Did we bring enough crates?",
                  "Dot", "Let’s check the cargo list twice. Once for crates, once for lights.",
                  "Eight crates, thirteen lights. Help me stack the next load."),
            .init("Lanterns", "Finch", "The labels got wet. How many of these crates hold two lanterns?",
                  "Pip", "Let’s count one lantern per crate first. How many extra lights are there?",
                  "Six extra lights, six big crates. I’ll mark the lids."),
            .init("Lock", "Dot", "The keeper’s map is locked in this box. The code is the value of a.",
                  "Finch", "One line adds b, the other takes it away. Try adding the lines.",
                  "Four. Click! There’s a little star on the map."),
            .init("Wheel", "Finch", "We’ve cast off! Pip, does that dial show miles per minute?",
                  "Pip", "Miles per hour. We’ll need to change the minutes in our log to hours.",
                  "Twelve miles an hour. I can see the fair from here!"),
            .init("Car", "Pip", "The keeper came by car. Can we use our ferry trick for a road trip?",
                  "Dot", "Sure. How many miles did the car cover per hour on average?",
                  "Sixty miles an hour! A lot quicker than this boat."),
            .init("Clock", "Dot", "Three miles to go. How many minutes do we have to unpack?",
                  "Finch", "Find the fraction of an hour. I’ll get my watch.",
                  "Fifteen minutes. I’ll untangle the lantern strings."),
            .init("Buoy", "Dot", "The log shows two speeds at the buoy. Why the difference?",
                  "Pip", "The tide gave us a push one way. How fast would we go in still water?",
                  "Fourteen miles an hour. That’s halfway between the two speeds."),
            .init("Waves", "Pip", "The waves are racing us to the dock! How fast is this current?",
                  "Finch", "Compare our two speeds in this channel. The current counts twice in the gap.",
                  "Three miles an hour. I’ll toss the rope to the dock crew.")
        ],
        7: [
            .init("Map", "Dot", "The star marks the lighthouse. Can we find the center of each ring?",
                  "Pip", "I’ll hold the map flat. Let’s try the keeper’s example first.",
                  "Four left and one up. I’ll mark that ring right there."),
            .init("Compass", "Finch", "I’m drawing the next ring. How far apart should the compass tips be?",
                  "Dot", "From the center to the edge. The equation gives you that distance squared.",
                  "Four units. One smooth turn and there’s our circle."),
            .init("Lantern", "Pip", "A lantern for every step from the middle to the edge?",
                  "Finch", "That’s what the keeper wrote. Find the radius and I’ll help you carry them.",
                  "Nine lanterns. Mind the star bun in my pocket!"),
            .init("Posts", "Finch", "I found one spot for a lantern post. Why are there two marks?",
                  "Dot", "Stand on the middle marker. Can you walk the same distance in two directions?",
                  "Minus three and eleven. I’ll take the left post."),
            .init("Arrow", "Dot", "This arrow points left. Do I start counting at zero?",
                  "Pip", "Start at minus one, where the arrow sits. Which sign takes us left?",
                  "Minus seven. I can hear the drums from here."),
            .init("Drum", "Pip", "The drummer gave us a puzzle. Multiply the two post numbers!",
                  "Finch", "There’s one on each side of marker three. Watch those signs!",
                  "Minus forty. Hear that drumroll? That’s our cue!"),
            .init("Pier", "Pip", "The lights make a circle, but the parade goes straight down the pier.",
                  "Dot", "Find both places where the circle meets the pier. What’s y there?",
                  "Minus six and two on the pier. I’ll hang a light at each crossing."),
            .init("Lighthouse", "Dot", "The keeper’s waiting at the end of the last route. How far is it, Pip?",
                  "Pip", "Find the gap between the crossings. I’ve got a delivery to make!",
                  "Twenty-four steps! Pip, the keeper spotted your star bun!")
        ]
    ]
}
