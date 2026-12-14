/// Station Seven is an original fiction serial. Existing SAT bank IDs stay stable for old notebooks.
enum RadioStories {
    static let all = [episode1, episode2, episode3, episode4, episode5, episode6, episode7]

    static let episode1 = HarborLesson(
        number: 1, title: "Dead air",
        blurb: "An unlisted station starts broadcasting after closing time. Use context clues to catch its message.",
        ending: "You found the first lead!",
        payoff: "The last sound on the tape is a camera shutter. Someone left a print at the photo lab.",
        art: "SignalScene1",
        chapters: [
                StoryChapter(start: 0, speaker: "Finch", setting: "Tuning desk",
                             art: "SignalScene1", skill: "Read around a word", steps: [
                    .init("The dial says “muted.” Did we lose the sound?", "The tune was muted…", "Start with the word in its sentence. Think of more than one possible meaning."),
                    .init("I can still hear it if I lean closer.", "…but I could hear it up close.", "The word “but” signals a contrast. Something faint can still be heard."),
                    .init("Right. It’s quiet. Let’s turn it up.", "muted → quiet", "Substitute your meaning and reread the whole sentence.")
                ]),
                StoryChapter(start: 3, speaker: "Finch", setting: "Tape shelf",
                             art: "SignalScene1", skill: "Trace a sequence", steps: [
                    .init("The reel says “play after the bell.” What comes first?", "Play after the bell.", "Look for a word that orders events."),
                    .init("“After” puts the bell before the playback.", "bell → playback", "Write down the two actions in time order."),
                    .init("I’ll wait for the chime. There it is!", "First ring. Then play.", "Read your sequence back against the original directions.")
                ]),
                StoryChapter(start: 6, speaker: "Dot", setting: "Sound booth",
                             art: "SignalScene1", skill: "Make a careful inference", steps: [
                    .init("There’s a warm mug next to a wet coat.", "warm mug + wet coat", "Begin with what you can actually observe."),
                    .init("Someone may have come in recently. Do we know who?", "A recent visitor is likely.", "A good inference fits the clues without adding an identity or motive."),
                    .init("No. I’ll leave the name blank.", "Name unknown", "Reject a guess if even one of its details needs extra evidence.")
                ])
        ],
        drills: [
                .choice("Words in context", "The signal was faint. Dot had to press her ear to the speaker to hear it.\n\nWhat does “faint” mean here?",
                        ["unsteady", "barely audible", "brief", "unfamiliar"], "B",
                        "Needing to get close to the speaker tells us the sound was very quiet."),
                .pair("Context clues", "The transmission was intermittent. Which TWO details show that it stopped and started?",
                        ["It cut out twice.", "The speaker whispered.", "It came back after a pause.", "The voice sounded familiar."], "AC",
                        "Cutting out and returning both show breaks in the signal. Volume and familiarity tell us other things."),
                .bank("sat-rw-003"),
                .order("Sequence", "Fit the reel before playback. Label the recording afterward. Tap the steps in time order.",
                        ["Play the tape", "Label the recording", "Fit the reel"], "CAB",
                        "Fit the reel first. Play it next. The label goes on after playback."),
                .choice("Sequence", "A bell sounds just before a click. A low hum follows the click. Which sound comes second?",
                        ["the hum", "the bell", "the click", "a whistle"], "C",
                        "The bell precedes the click and the hum follows it. The click falls between them."),
                .choice("Text evidence", "Monday’s recording ended in a hum. Tuesday’s ended in a click, as did every recording after it. Which entry first shows the new ending?",
                        ["Monday", "Wednesday", "Thursday", "Tuesday"], "D",
                        "Tuesday is the earliest entry with a click. Later recordings repeat the pattern."),
                .pair("Evidence", "Which TWO details directly support the idea that a print was made at Moon Lab?",
                        ["A moon is in the sky.", "The print has a Moon Lab stamp.", "The print is glossy.", "Its serial number appears in Moon Lab’s print log."], "BD",
                        "The stamp and matching log connect the print to the lab. A moon in a photo could be a coincidence."),
                .choice("Inference", "A print carries the lab’s stamp and a number matching a lab receipt. What does this most strongly suggest?",
                        ["The lab handled the print.", "The lab owns the radio.", "The picture was taken at night.", "The photographer lives nearby."], "A",
                        "Both marks connect the print to the lab. They give no location for the photographer, time of day, or owner of the radio.")
        ],
        subject: .reading, dialogue: [
                .init("Radio", "Finch", "The studio closed an hour ago. Why is that radio talking?", "Pip",
                      "There’s a voice under the static. Help me tune in.", "I can hear someone counting down!", symbol: "radio.fill"),
                .init("Dial", "Dot", "The needle keeps drifting left.", "Finch",
                      "Hold it steady. I’ll write down what we hear.", "A voice says “This is Station Seven.”", symbol: "dial.medium.fill"),
                .init("Note", "Pip", "“Seven” is penciled in the margin. Did we just find the station?", "Dot",
                      "Only a guess. Look at this old science script beside the dial.", "Let’s pencil in Seven until we have proof.", symbol: "note.text"),
                .init("Reel", "Finch", "There’s a tape jammed behind the radio.", "Dot",
                      "Careful! The box has instructions in tiny print.", "The reel turns and a second voice comes through.", symbol: "recordingtape"),
                .init("Bell", "Dot", "I heard a bell. Was that on the tape or outside?", "Pip",
                      "I’ll rewind it. Read the timing notes while I listen.", "The bell repeats at the same point on the tape.", symbol: "bell.fill"),
                .init("Log", "Pip", "Every recording ends in the same click.", "Finch",
                      "Our log has a list of times. When did that pattern start?", "The first click was recorded the night the lab opened.", symbol: "book.closed.fill"),
                .init("Print", "Dot", "A photo just slid out of the tape box!", "Pip",
                      "What can we tell from the back?", "That purple stamp belongs to a photo lab.", symbol: "photo.fill"),
                .init("Camera", "Finch", "That click sounds like an old camera.", "Dot",
                      "And the photo was taken through a studio window. What should we investigate?", "Grab the print. We’re going to Moon Lab.", symbol: "camera.fill")
        ]
    )

    static let episode2 = HarborLesson(
        number: 2, title: "Double take",
        blurb: "Two photos show the same empty street. Compare captions and find the detail that moved.",
        ending: "The second photo has a clue!",
        payoff: "A reflection spells out GLASSHOUSE. Finch takes both prints to the garden on the hill.",
        art: "SignalScene2",
        chapters: [
                StoryChapter(start: 0, speaker: "Pip", setting: "Photo lab",
                             art: "SignalScene2", skill: "Find the central idea", steps: [
                    .init("This envelope holds six shots. How should we label them?", "Six views of one corner", "A useful main idea covers the whole set."),
                    .init("Five have bicycles and all six show the same mural changing.", "The mural changes in every frame.", "Find a detail that recurs and ask what the author shows about it."),
                    .init("So our title should mention how the mural changed.", "A mural takes shape", "Choose a precise summary that covers the beginning and the end.")
                ]),
                StoryChapter(start: 3, speaker: "Dot", setting: "Light table",
                             art: "SignalScene2", skill: "Compare two accounts", steps: [
                    .init("The lab book says “no visitors.” The diary says “one visitor.”", "Book · no visitors", "Track who made each claim."),
                    .init("Wait a moment. The book covers Friday and the diary covers Saturday.", "Diary · one on Saturday", "Check that both texts describe the same time and place."),
                    .init("So both accounts can be true.", "Two days, two counts", "Apparent disagreement can disappear when the scope changes.")
                ]),
                StoryChapter(start: 6, speaker: "Pip", setting: "Print tray",
                             art: "SignalScene2", skill: "Explain a detail’s job", steps: [
                    .init("Why would the writer mention a smear on the glass?", "The glass was smeared.", "Ask what question the detail helps answer."),
                    .init("The next line says the street name was hard to read.", "The name looked blurry.", "Compare the detail with what comes immediately after it."),
                    .init("The smear explains the blur.", "smear → blurred name", "State the relationship rather than repeating the detail.")
                ])
        ],
        drills: [
                .choice("Central idea", "The photographer returned to one bench at dawn each month. In spring, blossoms covered it. By autumn, dry leaves filled its cracks. What is the main focus?",
                        ["How to build a bench", "Why trees shed leaves", "Seasonal changes at one spot", "A competition among photographers"], "C",
                        "The bench stays in place while the seasons change what covers it."),
                .pair("Supporting details", "Which TWO observations support the claim that the photographer returned to the same spot over many months?",
                        ["The same chipped bench appears in each frame.", "The camera was expensive.", "One print is larger.", "The dates run from May to October."], "AD",
                        "One detail identifies the location. The other establishes the span of time."),
                .choice("Central idea", "In both prints the street is empty and the bench is dry. Only the window changes. In the second print a paper bird hangs behind the glass. Which title fits best?",
                        ["A rainy afternoon", "A new arrival in the window", "A busy market", "How birds fly"], "B",
                        "The paper bird is the only change between the two views."),
                .choice("Cross-text connections", "Pip saw an empty window at nine. Dot saw a paper bird there at noon. Which event best reconciles the accounts?",
                        ["The shop opened last year.", "The street is narrow.", "The bird was blue.", "Someone hung the bird at eleven."], "D",
                        "Eleven falls after Pip’s visit and before Dot’s. Both observations could be accurate."),
                .choice("Cross-text connections", "A diary describes a blue paper bird with silver feet. A lab note calls the bird blue but says its feet were hidden. Which detail do both sources confirm?",
                        ["The bird was blue.", "Its feet were visible.", "It had a silver beak.", "It was outdoors."], "A",
                        "Both writers describe the color as blue. Only one reports seeing the feet."),
                .order("Text structure", "The window began empty. A bird appeared facing left, then turned right. Arrange the frames from earliest to latest.",
                        ["Bird facing right", "Empty window", "Bird facing left"], "BCA",
                        "The empty window comes first, followed by the left-facing bird and finally the right-facing bird."),
                .choice("Purpose", "“The sign appeared backward in the print. Finch held it up to a mirror and read it aloud.” Why mention the backward letters?",
                        ["To name the photographer", "To show when the shop opened", "To explain Finch’s use of a mirror", "To describe the size of the sign"], "C",
                        "Reversed lettering gives Finch a reason to use the mirror."),
                .pair("Evidence", "Which TWO details connect the bird to a particular greenhouse?",
                        ["Its tag says “Hill Glasshouse.”", "Its folds form a triangle.", "It casts a long shadow.", "The Hill Glasshouse log lists this bird’s number."], "AD",
                        "The named tag and matching inventory identify a particular place. The shape and shadow could belong to many objects.")
        ],
        subject: .reading, dialogue: [
                .init("Envelope", "Pip", "The lab kept two prints under the same number.", "Finch",
                      "Same street, same bench. Why keep both?", "The lab wanted us to compare them.", symbol: "envelope.fill"),
                .init("Lens", "Dot", "There’s a white spot on the glass of the lens.", "Pip",
                      "Let’s read the photographer’s notes before we wipe anything.", "The little spot marks a reflection.", symbol: "camera.aperture"),
                .init("Caption", "Finch", "One caption just says “Street.” That could be anywhere.", "Dot",
                      "Can we give it a title that explains why the pair matters?", "The prints show a change in the shop window.", symbol: "captions.bubble.fill"),
                .init("Window", "Dot", "One witness saw a bird. Another swears the window was empty.", "Finch",
                      "What time did they each look?", "The bird appeared at lunchtime.", symbol: "square.grid.2x2.fill"),
                .init("Notebook", "Pip", "The lab book mentions a folded wing.", "Dot",
                      "The diary does too. Let’s find what both writers noticed.", "Both saw an unusual blue fold.", symbol: "book.fill"),
                .init("Strip", "Finch", "The negatives fell out of their sleeves.", "Pip",
                      "Let’s put them back by the window display.", "Now we can see the moment the bird turned.", symbol: "film.fill"),
                .init("Mirror", "Pip", "The letters are backward. Did someone write them that way?", "Finch",
                      "Try the little mirror by the trays.", "The mirror makes the first five letters readable.", symbol: "rectangle.on.rectangle.fill"),
                .init("Sign", "Dot", "I see GLASS. There’s more under the frame.", "Pip",
                      "Two details here might tell us where to look next.", "GLASSHOUSE! Take the path up the hill.", symbol: "signpost.right.fill")
        ]
    )

    static let episode3 = HarborLesson(
        number: 3, title: "Green ink",
        blurb: "A paper bird in the greenhouse carries a weather report with missing connections. Follow the logic to a hidden address.",
        ending: "The address is complete!",
        payoff: "Green ink dries on a ticket for the 4 o’clock train. Its destination is a station that closed years ago.",
        art: "SignalScene3",
        chapters: [
                StoryChapter(start: 0, speaker: "Dot", setting: "Fern room",
                             art: "SignalScene3", skill: "Connect cause and effect", steps: [
                    .init("The door swung open. All our tags blew away!", "A gust blew in.", "Identify which event caused the other."),
                    .init("The gust came first. Losing the tags came next.", "gust → scattered tags", "Try “because” before the cause to test the link."),
                    .init("We can put “as a result” before the effect.", "As a result, the tags flew.", "Choose a transition that signals the relationship.")
                ]),
                StoryChapter(start: 3, speaker: "Finch", setting: "Orchid bench",
                             art: "SignalScene3", skill: "Notice a contrast", steps: [
                    .init("All the buds opened this morning. That one is still shut.", "Most buds opened.", "Name the pattern established by the first sentence."),
                    .init("One flower breaks that pattern.", "One stayed closed.", "If the next idea goes against the pattern, signal a contrast."),
                    .init("“However” warns us to expect a change.", "However, one stayed closed.", "Read across the transition and check that the change makes sense.")
                ]),
                StoryChapter(start: 6, speaker: "Finch", setting: "Seed cabinet",
                             art: "SignalScene3", skill: "Distinguish examples", steps: [
                    .init("The list says “many seeds travel by air.”", "A general claim", "A broad statement can be followed by a specific case."),
                    .init("Like a dandelion seed on its little parachute?", "One case · dandelions", "Check that the detail actually belongs to the group."),
                    .init("Exactly. I’d introduce that with “for example.”", "For example, dandelions…", "Examples illustrate a claim. Another independent point needs a different link.")
                ])
        ],
        drills: [
                .choice("Transitions", "A loose valve let water spray across the desk. ___ the ink on the note ran.",
                        ["Likewise,", "As a result,", "For example,", "Instead,"], "B",
                        "The spray caused the ink to run. “As a result” introduces that effect."),
                .bank("sat-rw-004"),
                .order("Logical sequence", "The can tipped, causing a spill that dissolved the ink. Place the three events in causal order.",
                        ["Water spilled.", "The ink dissolved.", "The can tipped."], "CAB",
                        "The tip caused the spill. The spill exposed the ink to water."),
                .choice("Transitions", "The real flowers drooped in the heat. ___ the paper orchid kept its shape.",
                        ["Therefore,", "Similarly,", "For instance,", "However,"], "D",
                        "Keeping its shape sets the paper orchid apart from the drooping flowers."),
                .pair("Transitions", "The sign promised bright light. ___ the shelf was dark. Choose TWO transitions that express contrast.",
                        ["Yet", "Consequently,", "However,", "For example,"], "AC",
                        "“Yet” and “However” both introduce a result that goes against the promise."),
                .choice("Transitions", "One side of the label was blank. The other side, ___ held a detailed list.",
                        ["for example,", "by contrast,", "as a result,", "likewise,"], "B",
                        "A detailed list contrasts with a blank surface. The commas set off “by contrast.”"),
                .choice("Transitions", "Several plants double as clues. ___ the fern marks the drawer containing a train ticket.",
                        ["Nevertheless,", "Previously,", "For example,", "Therefore,"], "C",
                        "The fern is one specific instance of a plant serving as a clue."),
                .choice("Transitions", "The front of the ticket gives a destination. ___ the back provides a departure time. Which transition adds another detail?",
                        ["In addition,", "On the contrary,", "Instead,", "Consequently,"], "A",
                        "Both sides provide useful details. The second adds information without contradicting or resulting from the first.")
        ],
        subject: .reading, dialogue: [
                .init("Leaf", "Dot", "Is that the blue bird from the photograph?", "Finch",
                      "Yes! A leaf is stuck to its wing. The note is soaked.", "The sprinkler washed out a few words.", symbol: "leaf.fill"),
                .init("Bridge", "Finch", "A little bridge is drawn on the leaf.", "Pip",
                      "There’s an old travel bulletin beside it. Does the route still work?", "The bulletin points us toward a ferry stop.", symbol: "tram.fill"),
                .init("Watering can", "Pip", "Every time I water the leaf, more ink disappears!", "Dot",
                      "Set it down. Let’s work out the order of events.", "Dry paper keeps the rest of the message safe.", symbol: "drop.fill"),
                .init("Orchid", "Finch", "The lilies have wilted. This orchid looks strangely fresh.", "Dot",
                      "Look closer. It’s another piece of paper.", "Someone hid the second half of the note inside it.", symbol: "camera.macro"),
                .init("Tag", "Dot", "This tag says “bright.” The shelf underneath is dark.", "Pip",
                      "How many ways could we signal that surprise?", "A silver label appears under the shelf.", symbol: "tag.fill"),
                .init("Shade", "Pip", "One side of the label is blank.", "Finch",
                      "Tilt it into the light. The other side has a message.", "The message lists plants next to numbers.", symbol: "sun.max.fill"),
                .init("Seed box", "Finch", "Someone numbered the drawers with plant names.", "Pip",
                      "Which entry gives us an example of a numbered plant?", "The fern drawer is number four.", symbol: "shippingbox.fill"),
                .init("Ticket", "Dot", "A ticket fell out! I can make out “station.”", "Finch",
                      "There’s a second clue on the back. It adds a time.", "The train leaves at four. We’d better hurry.", symbol: "ticket.fill")
        ]
    )

    static let episode4 = HarborLesson(
        number: 4, title: "Track four",
        blurb: "A silent railway terminal has a board full of scrambled messages. Fix the announcements to locate the next recording.",
        ending: "The platform speaks again!",
        payoff: "A luggage cart rolls out of the tunnel carrying a theater trunk. There’s a tiny microphone inside.",
        art: "SignalScene4",
        chapters: [
                StoryChapter(start: 0, speaker: "Pip", setting: "Station hall",
                             art: "SignalScene4", skill: "Find the real subject", steps: [
                    .init("The row of clocks… do I say “tick” or “ticks”?", "The row of clocks ___", "Locate the noun that the sentence is about."),
                    .init("Cover up “of clocks” for a moment.", "The row ___", "A phrase starting with “of” can hide the subject."),
                    .init("One row ticks. We’ve got it.", "The row ticks.", "Match the verb to the head noun, then restore the extra words.")
                ]),
                StoryChapter(start: 3, speaker: "Dot", setting: "Ticket office",
                             art: "SignalScene4", skill: "Check indefinite pronouns", steps: [
                    .init("Each of these keys looks different.", "Each of these keys ___", "Words such as “each” can stand in for the subject."),
                    .init("If I test them one at a time, each turns by itself.", "each → one at a time", "“Each” takes a singular verb even before a plural noun in an “of” phrase."),
                    .init("One turns the lock!", "Each key turns.", "“Neither” also takes a singular verb in formal edited English.")
                ]),
                StoryChapter(start: 6, speaker: "Finch", setting: "Platform four",
                             art: "SignalScene4", skill: "Keep time consistent", steps: [
                    .init("The log says “yesterday.” Which tense fits then?", "Yesterday, we ___", "Use time expressions to choose a tense."),
                    .init("We checked the board and waited on the platform.", "checked + waited", "Actions completed together in the past usually share a tense."),
                    .init("The next line begins “today.” Now we can shift.", "Today, we wait.", "Shift tense when the time frame changes.")
                ])
        ],
        drills: [
                .choice("Subject-verb agreement", "The row of clocks above the doors ___ on a single motor.",
                        ["run", "are running", "runs", "have run"], "C",
                        "The subject is the singular “row.” Set aside “of clocks” and choose “runs.”"),
                .bank("sat-rw-001"),
                .pair("Subject-verb agreement", "Which TWO subjects need the plural verb “lead” in “___ lead to the platform”?",
                        ["The pair of tracks", "Both rails", "The row of lamps", "Two narrow paths"], "BD",
                        "“Rails” and “paths” are plural. The other subjects have singular heads, “pair” and “row.”"),
                .choice("Agreement", "Each of the keys ___ a tiny number on its handle.",
                        ["has", "have", "are showing", "were showing"], "A",
                        "“Each” is singular, so “has” agrees. The plural “keys” is inside a phrase."),
                .bank("sat-rw-005"),
                .order("Sentence structure", "Build a complete statement beginning with “Every.” Tap the parts in order.",
                        ["a silver star.", "Every ticket", "bears"], "BCA",
                        "“Every ticket” is the subject, “bears” is its singular verb, and “a silver star” names what it bears."),
                .choice("Verb tense", "Yesterday the engineer tested the whistle and ___ the sound on tape.",
                        ["records", "will record", "is recording", "recorded"], "D",
                        "Both actions happened yesterday. “Recorded” matches the past-tense verb “tested.”"),
                .choice("Verb tense", "Last night the stage crew packed the trunk. Right now, Pip ___ it for the first time.",
                        ["opened", "is opening", "had opened", "will open"], "B",
                        "“Right now” shifts to an action in progress in the present. “Is opening” marks that shift.")
        ],
        subject: .reading, dialogue: [
                .init("Clock", "Pip", "Why are there six clocks and only one hand moving?", "Dot",
                      "The station board explains it, but one word is gone.", "The whole row runs on a single motor.", symbol: "clock.fill"),
                .init("Book cart", "Finch", "A cart of essays is blocking the stairs.", "Pip",
                      "The catalog card is missing its verb. Can we repair it?", "The cart belongs to the traveling library.", symbol: "books.vertical.fill"),
                .init("Tracks", "Dot", "Two tracks vanish into a wall. Is this a trick?", "Finch",
                      "Let’s find the plural subjects on the map.", "Two painted tracks hide a real door.", symbol: "arrow.triangle.branch"),
                .init("Key", "Dot", "There’s a whole ring of keys here.", "Pip",
                      "I’ll try the brass ones. You read the tag.", "One key opens the ticket office.", symbol: "key.fill"),
                .init("Plans", "Finch", "There are two proposals for reopening this place.", "Dot",
                      "Does either of them tell us where the train went?", "Both proposals leave the route undecided.", symbol: "doc.on.doc.fill"),
                .init("Speaker", "Pip", "The speaker is crackling again!", "Finch",
                      "The announcement is in pieces. Start with “Every.”", "It says the train was part of a show.", symbol: "speaker.wave.2.fill"),
                .init("Whistle", "Finch", "That whistle came from the empty tunnel.", "Pip",
                      "The log says it happened yesterday too.", "Someone recorded it for a sound effect.", symbol: "wind"),
                .init("Trunk", "Dot", "A trunk is rolling toward us. Look at that star!", "Finch",
                      "It matches the theater logo on the ticket.", "The microphone inside is labeled “Act Two.”", symbol: "suitcase.fill")
        ]
    )

    static let episode5 = HarborLesson(
        number: 5, title: "The lost act",
        blurb: "A stage script has lost its punctuation and its final page. Rehearse the lines to find the next clue.",
        ending: "The curtain lifts!",
        payoff: "Behind the scenery, a clock face opens like a door. A reporter has left a notebook on the stairs.",
        art: "SignalScene5",
        chapters: [
                StoryChapter(start: 0, speaker: "Pip", setting: "Stage door",
                             art: "SignalScene5", skill: "Mark an opening clause", steps: [
                    .init("Our script starts “When the lights dim.” Is that a whole sentence?", "When the lights dim", "A clause starting with “when” can leave the listener waiting."),
                    .init("I’m waiting to hear what happens next.", "When the lights dim, …", "A comma separates an opening dependent clause from the main clause."),
                    .init("Then the cast enters. Places, everyone!", "When the lights dim, we enter.", "Check that the words after the comma can stand alone here.")
                ]),
                StoryChapter(start: 3, speaker: "Dot", setting: "Orchestra pit",
                             art: "SignalScene5", skill: "Join complete thoughts", steps: [
                    .init("“Pip sang. Dot laughed.” Both lines can stand alone.", "Pip sang. Dot laughed.", "Check each part for a subject, a verb and a complete thought."),
                    .init("Can we turn them into one sentence with “and”?", "Pip sang, and Dot laughed.", "A comma plus a coordinating conjunction can join two complete clauses."),
                    .init("Yes! A comma alone would leave a splice.", "two clauses → one sentence", "A period also works if you want two separate sentences.")
                ]),
                StoryChapter(start: 6, speaker: "Pip", setting: "Prop room",
                             art: "SignalScene5", skill: "Set off extra information", steps: [
                    .init("“Dot, our director, bows.” Can I take out the middle?", "Dot, our director, bows.", "Extra information can interrupt a complete sentence."),
                    .init("“Dot bows” still works.", "Dot bows.", "Remove the aside to check that the sentence remains intact."),
                    .init("Put it back with a comma on each side.", ", our director,", "Mark both ends of an inserted, nonessential description.")
                ])
        ],
        drills: [
                .choice("Punctuation", "When the last guest ___ the actors took their places. Which choice completes the sentence in Standard English?",
                        ["arrived", "arrived,", "arrived.", "arrived and"], "B",
                        "“When the last guest arrived” sets up the action. A comma separates that opening clause from the main clause."),
                .bank("sat-rw-002"),
                .order("Clause order", "Build a sentence starting with “After.” Put the clauses and punctuation in order.",
                        ["the bell rings.", "After the curtain rises", ","], "BCA",
                        "The introductory clause ends after “rises.” The comma goes before the main clause “the bell rings.”"),
                .choice("Sentence boundaries", "Which version joins the two complete thoughts in one standard sentence?",
                        ["Dot plays, Pip listens.", "Dot plays Pip listens.", "Dot plays. And Pip listens.", "Dot plays, and Pip listens."], "D",
                        "Both clauses have subjects and verbs. A comma and “and” join them into one sentence."),
                .pair("Sentence boundaries", "Which TWO versions use standard sentence boundaries?",
                        ["Pip taps. Dot waits.", "Pip taps Dot waits.", "Pip taps, and Dot waits.", "Pip taps, Dot waits."], "AC",
                        "A period separates the thoughts. A comma with “and” joins them. A bare comma or a space cannot do that job here."),
                .choice("Punctuation", "The beam moved, ___ Finch followed it. Which choice joins the two actions as equally important events that both happened?",
                        ["because", "and", "although", "unless"], "B",
                        "“And” coordinates the two actions. The other words would make one clause dependent or conditional."),
                .choice("Nonessential details", "Dot, the show’s ___ turns the clock hands. Which choice correctly closes the extra description?",
                        ["director", "director and", "director,", "director."], "C",
                        "“The show’s director” adds information about Dot. The second comma closes the aside before “turns.”"),
                .choice("Punctuation", "The tower, which overlooks the ___ has a narrow staircase. Which choice completes the aside?",
                        ["stage,", "stage", "stage and", "stage."], "A",
                        "“Which overlooks the stage” gives extra detail about the tower. A second comma returns us to “has.”")
        ],
        subject: .reading, dialogue: [
                .init("Mask", "Pip", "The mask on this door is grinning at me.", "Finch",
                      "Try reading its line. A pause might unlock the door.", "The latch clicked when you paused.", symbol: "theatermasks.fill"),
                .init("Agenda", "Dot", "The cast left its meeting agenda here.", "Pip",
                      "Read the first line to see what they did before rehearsal.", "Someone circled a missing page on the agenda.", symbol: "list.bullet.rectangle.fill"),
                .init("Curtain", "Finch", "I found two halves of a stage direction.", "Dot",
                      "Give the curtain operator a complete cue.", "The curtain rises on an empty stage.", symbol: "rectangle.split.2x1.fill"),
                .init("Piano", "Dot", "There’s a note on the piano. Literally one note.", "Finch",
                      "One key plays the same tone as Station Seven!", "The tuning note connects the stage to the radio.", symbol: "pianokeys"),
                .init("Drum", "Pip", "The drum has two lines written on its rim.", "Dot",
                      "Let’s find two ways to read them without a run-on.", "The drumbeat spells out a cue for the lights.", symbol: "music.note"),
                .init("Spotlight", "Finch", "I’m in the spotlight. I did not agree to a solo.", "Pip",
                      "Follow the beam. There’s a line painted on the floor.", "The beam points at a cardboard clock.", symbol: "flashlight.on.fill"),
                .init("Script", "Pip", "The last page was taped under the clock.", "Finch",
                      "Read the part about Dot. There’s a direction hidden in it.", "Dot has to turn the painted hands to midnight.", symbol: "doc.text.fill"),
                .init("Door", "Dot", "The clock face is opening!", "Pip",
                      "Behind it is a real staircase. Read the warning first.", "Take the notebook. The next stop is upstairs.", symbol: "door.left.hand.open")
        ]
    )

    static let episode6 = HarborLesson(
        number: 6, title: "Borrowed time",
        blurb: "A reporter’s notebook tells three versions of the midnight show. Use the right evidence to reconstruct its last broadcast.",
        ending: "You found the original recording!",
        payoff: "The reporter hid the reel inside the clock. Its label reads “Return to the roof before midnight.”",
        art: "SignalScene6",
        chapters: [
                StoryChapter(start: 0, speaker: "Finch", setting: "Tower stairs",
                             art: "SignalScene6", skill: "Write for a goal", steps: [
                    .init("The reporter kept notes on two bells. How do we introduce the older one?", "West bell · 1902", "Read the writing goal before choosing details."),
                    .init("The east bell was installed in 1950. We should compare dates.", "East bell · 1950", "A comparison needs two relevant facts and a shared scale."),
                    .init("So the west bell came first.", "West predates east.", "Connect the facts in a sentence that directly meets the goal.")
                ]),
                StoryChapter(start: 3, speaker: "Dot", setting: "Clock room",
                             art: "SignalScene6", skill: "Read a data summary", steps: [
                    .init("This chart counts listeners on two nights.", "Friday · 30 listeners", "Identify the quantity and the unit before comparing values."),
                    .init("Saturday shows forty-five. That’s fifteen more.", "Saturday · 45 listeners", "Subtract the earlier count from the later count to measure the change."),
                    .init("We know the size of the change. Do we know why?", "Increase · 15 listeners", "A difference in counts alone does not explain its cause.")
                ]),
                StoryChapter(start: 6, speaker: "Dot", setting: "Bell frame",
                             art: "SignalScene6", skill: "Qualify a claim", steps: [
                    .init("There’s one recording marked “test.” Does that prove a full series aired?", "One test recording exists.", "Separate the evidence from the size of the claim."),
                    .init("We can say they recorded at least one test.", "at least one test", "Words like “all” and “always” need much broader evidence."),
                    .init("Let’s put only what we know on the label.", "Recorded · airing unknown", "Recording a program and broadcasting it are separate events.")
                ])
        ],
        drills: [
                .choice("Rhetorical synthesis", "Notes · Hall clock installed in 1910. Tower clock installed in 1890. Both still run. Which sentence emphasizes the difference in installation dates?",
                        ["Both clocks still run.", "One clock stands in the hall.", "The tower clock is taller.", "The tower clock was installed 20 years earlier."], "D",
                        "The date difference is 20 years. Only the last sentence compares when the clocks were installed."),
                .pair("Relevant evidence", "A reporter wants to compare how far two bells could be heard. Which TWO notes are most useful?",
                        ["The high bell was heard 3 km away.", "The low bell was made of brass.", "The high bell was blue.", "The low bell was heard 1 km away."], "AD",
                        "Both distances measure the same feature for different bells. Material and color do not supply that comparison."),
                .choice("Rhetorical synthesis", "Notes · Mira hosted Station Seven. She wore red boots. Her last show aired in 1988. Which line introduces Mira by her role?",
                        ["Mira wore red boots.", "Mira hosted Station Seven.", "The year was 1988.", "Mira liked clocks."], "B",
                        "The goal asks what Mira did. Hosting the station identifies her role."),
                .choice("Data evidence", "The desk logged 12 calls after the first chime and 20 after the second. Which claim is supported?",
                        ["Calls doubled.", "Every caller heard both bells.", "The second count was eight higher.", "The chime caused all calls."], "C",
                        "Twenty minus twelve is eight. The figures cannot establish a cause or identify individual callers."),
                .order("Quantitative evidence", "Letters received · Roof 18, Garden 7, Theater 12. Arrange the locations from fewest letters to most.",
                        ["Theater", "Roof", "Garden"], "CAB",
                        "Seven is less than twelve, and twelve is less than eighteen. The order is Garden, Theater, Roof."),
                .choice("Limits of evidence", "Of 40 people who wrote to the station, 26 lived nearby. Which conclusion stays within the evidence?",
                        ["Most letter writers lived nearby.", "All listeners lived nearby.", "Nobody distant listened.", "Most residents sent letters."], "A",
                        "Twenty-six is more than half of forty. The sample includes only letter writers."),
                .choice("Precision", "A tape marked “roof rehearsal” contains a practice performance. No broadcast log survives. Which description is most accurate?",
                        ["Every show aired live.", "The roof was never used.", "No rehearsal took place.", "The crew recorded a rehearsal."], "D",
                        "The tape documents a practice performance. It cannot confirm whether the show aired."),
                .pair("Relevant evidence", "The crew needs the location and deadline for returning a reel. Which TWO notes answer those questions?",
                        ["The reel is silver.", "Take it to the roof.", "Arrive before midnight.", "The box weighs a pound."], "BC",
                        "The roof gives the destination. Midnight gives the deadline.")
        ],
        subject: .reading, dialogue: [
                .init("Pencil", "Finch", "The reporter drew two clocks on this page.", "Pip",
                      "We need to know which was installed first.", "The older clock has a hidden compartment.", symbol: "pencil"),
                .init("Ledger", "Dot", "These notes list every sound in the tower.", "Finch",
                      "We’re looking for the sound that reached the roof.", "The louder bell was the one heard upstairs.", symbol: "text.book.closed.fill"),
                .init("Portrait", "Pip", "I found a portrait signed “Mira.”", "Dot",
                      "We should introduce her before we quote her.", "Mira was the voice of Station Seven.", symbol: "person.crop.square.fill"),
                .init("Chart", "Dot", "The reporter counted calls during the show.", "Pip",
                      "Which headline would match those counts?", "More calls came in after the second chime.", symbol: "chart.bar.fill"),
                .init("Letters", "Finch", "Mira kept listeners’ letters in three bundles.", "Dot",
                      "Sort them by count. There might be a pattern.", "The biggest bundle came from the roof crew.", symbol: "envelope.open.fill"),
                .init("Pin", "Pip", "Every letter has a pinhole in the corner.", "Finch",
                      "Mira pinned some of them to a map. Does it show all listeners?", "We can only speak for the people who wrote in.", symbol: "mappin.and.ellipse"),
                .init("Tape box", "Dot", "There’s a metal box behind the clock face.", "Finch",
                      "It holds a tape labeled “rehearsal.” How should we describe it?", "This is a rehearsal for a rooftop broadcast.", symbol: "archivebox.fill"),
                .init("Ladder", "Finch", "The final label mentions the roof and midnight.", "Pip",
                      "We have minutes left. What do we need to take?", "Reel in hand, the crew climbs into the night.", symbol: "arrow.up.circle.fill")
        ]
    )

    static let episode7 = HarborLesson(
        number: 7, title: "On the air",
        blurb: "The crew has one night to edit the lost program, solve the mystery and send Station Seven back over the rooftops.",
        ending: "Station Seven is live!",
        payoff: "The signal was Mira’s old timer asking for a new host. You gave the story an ending. Across town, a listener turns up the radio.",
        art: "SignalScene7",
        chapters: [
                StoryChapter(start: 0, speaker: "Pip", setting: "Roof aerial",
                             art: "SignalScene7", skill: "Find the author’s aim", steps: [
                    .init("Mira wrote “Join us at midnight.” Why start that way?", "Join us at midnight.", "Look at the action the writer asks the audience to take."),
                    .init("“Join” sounds like an invitation.", "join → invite", "A command can invite, instruct or warn. Look for the intended effect."),
                    .init("So the goal is to bring listeners together.", "Goal · invite listeners", "Pick the purpose that explains the entire message.")
                ]),
                StoryChapter(start: 3, speaker: "Dot", setting: "Mixing desk",
                             art: "SignalScene7", skill: "Revise for clarity", steps: [
                    .init("My introduction says “repeat it again a second time.”", "repeat it again a second time", "Find words that express the same idea."),
                    .init("“Repeat” already means to do it again.", "repeat it", "Keep the shortest version that preserves the intended meaning."),
                    .init("That leaves us time for the whole story!", "Please repeat it.", "Check that the revision remains a complete, clear request.")
                ]),
                StoryChapter(start: 6, speaker: "Pip", setting: "Live studio",
                             art: "SignalScene7", skill: "End with the main idea", steps: [
                    .init("The whole story started with a voice looking for someone.", "Opening · an empty chair", "A strong conclusion returns to the central idea."),
                    .init("Now we’re sitting in that chair together.", "Ending · three new voices", "Show what changed instead of introducing an unrelated fact."),
                    .init("Let’s invite someone else to join us tomorrow.", "Pass the story on.", "A final invitation can extend the theme to the audience.")
                ])
        ],
        drills: [
                .choice("Purpose", "“If you can hear me, take the empty chair and tell the town a story of your own.” What is Mira asking listeners to do?",
                        ["Repair a chair", "Become storytellers", "Describe a broken radio", "Vote on the best show"], "B",
                        "“Tell the town a story of your own” invites a listener to take the host’s place."),
                .choice("Tone", "Which opening most directly welcomes first-time listeners?",
                        ["Our tower is old.", "The show began long ago.", "Regulars know the rules.", "New here? We’re glad you tuned in."], "D",
                        "The question addresses newcomers directly. “Glad” gives the greeting a welcoming tone."),
                .pair("Evidence", "Which TWO details support the claim that the signal started automatically?",
                        ["It began at exactly midnight each night.", "The booth had two seats.", "A timer was wired to the transmitter.", "The host wore headphones."], "AC",
                        "The fixed pattern and connected timer both point to automated playback."),
                .choice("Conciseness", "Which replacement keeps the meaning of “at this present moment” most concisely?",
                        ["in the distant past", "at a later time", "now", "on many occasions"], "C",
                        "“Now” expresses the entire time reference in one word."),
                .choice("Clarity", "Mira wrote a note. Finch will read it. Which line states both facts most clearly?",
                        ["Finch will read Mira’s note.", "She will read her note.", "Mira will read Finch’s note.", "Finch wrote a note for Mira."], "A",
                        "Naming Finch as the reader and Mira as the writer removes the ambiguity."),
                .order("Organization", "Introduce Mira before playing her interview. Thank listeners after the interview. Arrange the cards.",
                        ["Play interview", "Thank listeners", "Introduce Mira"], "CAB",
                        "The introduction prepares the audience for the interview. Thanks follow it."),
                .choice("Conclusions", "The show began with an empty chair and an invitation to tell a story. Three friends have now shared theirs. Which closing line best echoes the opening?",
                        ["The tower has four windows.", "The chair is yours tomorrow. What story will you tell?", "A storm may arrive next week.", "Our cables are very long."], "B",
                        "Offering the chair to another storyteller returns to the opening invitation while looking forward."),
                .choice("Central idea", "“I always thought you needed a special voice for radio,” a caller says. “Then I heard three friends tell a story together. Tomorrow I’ll try it too.” What changed?",
                        ["The caller moved to a new town.", "The caller learned to fix a radio.", "The caller decided to stop listening.", "The caller gained confidence to join in."], "D",
                        "The caller moves from doubting ordinary voices to wanting to participate.")
        ],
        subject: .reading, dialogue: [
                .init("Aerial", "Pip", "The aerial is humming the same note as the piano.", "Finch",
                      "That’s the opening cue. Read Mira’s message into the microphone.", "She wanted someone to finish her show.", symbol: "antenna.radiowaves.left.and.right"),
                .init("Microphone", "Dot", "Is this microphone on? Hello? Hello?", "Pip",
                      "Save your voice. Which line would welcome a new listener?", "A little green light blinks on the console.", symbol: "mic.fill"),
                .init("Timer", "Finch", "There’s a timer wired to the transmitter.", "Dot",
                      "So that’s why a closed station kept sending messages.", "It played the old call for a host every night.", symbol: "timer"),
                .init("Mixer", "Dot", "The introduction runs longer than the show!", "Finch",
                      "Trim anything that says the same thing twice.", "We have room for the story of the paper bird.", symbol: "slider.horizontal.3"),
                .init("Headphones", "Pip", "I told Finch that she should read her note. Whose note?", "Dot",
                      "Let’s name the person who wrote it.", "Finch holds up the note from Mira.", symbol: "headphones"),
                .init("Cue cards", "Finch", "The wind just scattered all my cue cards!", "Pip",
                      "Start with the interview and end with our sign-off.", "The cards are ready. We’re live in ten seconds.", symbol: "rectangle.stack.fill"),
                .init("Broadcast light", "Pip", "The red light is on. It’s really happening.", "Dot",
                      "We need a last line that brings us back to Mira’s invitation.", "Somewhere below, a window lights up.", symbol: "dot.radiowaves.left.and.right"),
                .init("Receiver", "Finch", "Listen! Someone’s calling from across town.", "Dot",
                      "It’s our first listener. What did they take away from the show?", "They’ve got a story for us tomorrow night.", symbol: "radio.fill")
        ]
    )
}
