import '../models/journey.dart';
import '../models/milestone.dart';

final roadToElyndor = Journey(
  id: 'road_to_elyndor',
  name: 'The Road to Elyndor',
  description:
      'A perilous 500 km journey through ancient lands to reach the fabled city of Elyndor, where ancient wisdom awaits those brave enough to make the trek.',
  milestones: const [
    Milestone(
      id: 'm_0',
      name: 'Ashvale Village',
      description: 'Your journey begins',
      distanceKm: 0.0,
      emoji: '🏡',
      storySnippet:
          'You stand at the edge of Ashvale, a quiet village nestled between rolling hills. The elders speak of a great city beyond the mountains — Elyndor, where ancient wisdom awaits those brave enough to make the journey. With a pack on your back and hope in your heart, you take your first step onto the road. Five hundred kilometres of wild, dangerous land lie ahead. Only the strong will make it.',
    ),
    Milestone(
      id: 'm_1',
      name: 'The Whispering Woods',
      description: '35 km from Ashvale',
      distanceKm: 35.0,
      emoji: '🌲',
      storySnippet:
          'The trees close in around you, their ancient boughs weaving a canopy that blocks out the sky. Strange lights flicker between the trunks — will-o-wisps, the villagers warned you about. You walk carefully, listening to the susurrus of leaves that almost sounds like whispered warnings. A fox darts across your path, its amber eyes meeting yours for a brief, knowing moment. Thirty-five kilometres behind you. The road ahead is longer still.',
    ),
    Milestone(
      id: 'm_2',
      name: 'Ridgeback Pass',
      description: '85 km — mountain crossing',
      distanceKm: 85.0,
      emoji: '⛰️',
      storySnippet:
          'The path climbs steeply to Ridgeback Pass, where the wind is fierce and cold. You pull your cloak tight and push forward. From the summit, you can see the lands stretching out in all directions — the dark smudge of the forest behind you, the silver ribbon of a river ahead, and somewhere in the distant haze, a faint glimmer that might be the spires of Elyndor. It feels impossibly far. But your legs are stronger than they were at Ashvale.',
    ),
    Milestone(
      id: 'm_3',
      name: 'The Ancient Mill',
      description: '145 km — riverside ruins',
      distanceKm: 145.0,
      emoji: '⚙️',
      storySnippet:
          'A crumbling stone mill sits beside a rushing stream, its wheel long since stopped. Inside you find shelter from a sudden rain and discover a tattered journal left by a previous traveler. The entries describe the road ahead with a mixture of wonder and dread. The final entry reads: "The lake ahead mirrors the sky in uncanny ways. Do not look into it too long." You close the journal and press on. You have walked 145 kilometres. Your body is becoming something it was not before.',
    ),
    Milestone(
      id: 'm_4',
      name: 'Shadowmere Lake',
      description: '230 km — the dark waters',
      distanceKm: 230.0,
      emoji: '🌊',
      storySnippet:
          'Shadowmere Lake lies glassy and still, its dark waters reflecting a sky that seems deeper than reality. You remember the warning from the mill and avert your gaze as you walk the shore. The stones beneath your feet are smooth and black. Something beneath the surface pulses — a slow, rhythmic heartbeat not your own. You quicken your pace. You have covered 230 kilometres. Nearly half the journey. You have earned the right to feel proud — but the hardest roads lie ahead.',
    ),
    Milestone(
      id: 'm_5',
      name: 'The Stone Bridge',
      description: '310 km — crossing the Thornfold',
      distanceKm: 310.0,
      emoji: '🌉',
      storySnippet:
          'A massive stone bridge, ancient beyond reckoning, spans the raging River Thornfold. Carved into its keystones are the faces of forgotten kings and queens. You pay nothing but your respect as you cross. The white water roars a hundred feet below, filling the air with cold mist. Three hundred and ten kilometres. More than half the journey lies behind you now. The road has changed you — your step is steadier, your will, harder.',
    ),
    Milestone(
      id: 'm_6',
      name: "Guardian's Tower",
      description: '400 km — the last outpost',
      distanceKm: 400.0,
      emoji: '🏰',
      storySnippet:
          "The last outpost before Elyndor is a crumbling tower where, legend says, a guardian once stood watch against the darkness that threatened to swallow the road. Now only moss and ravens inhabit it. But as you pass, a single raven lands on a stone before you and drops something at your feet — a small golden coin with Elyndor's crest. Four hundred kilometres walked. One hundred remain. This is the crucible. This is where most turn back. You do not turn back.",
    ),
    Milestone(
      id: 'm_7',
      name: 'Elyndor',
      description: 'Journey complete! 500 km',
      distanceKm: 500.0,
      emoji: '✨',
      storySnippet:
          "The gates of Elyndor rise before you, golden in the afternoon sun. Banners snap in the wind and the sound of bells fills the air. You have walked through forests and over mountains, past haunted lakes and ancient bridges, through storms and ambushes and the long silence of roads that tested everything you had. Five hundred kilometres. And you have arrived. The guards at the gate look at you differently than they look at others — they see it in your eyes. The road has made you into something remarkable. 'Welcome, traveler,' one says quietly. 'We've been expecting you.' Your quest is complete. But perhaps this is only the beginning.",
    ),
  ],
);
