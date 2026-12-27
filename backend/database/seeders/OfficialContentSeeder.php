<?php

namespace Database\Seeders;

use App\Models\Config;
use App\Models\Flashcard;
use App\Models\Post;
use App\Models\StudySet;
use App\Models\Topic;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

/**
 * Official starter content for real users: subject accounts run by the
 * app team (named after the app_name config, e.g. "QalinUp Science"), with long public flashcard sets and a few welcome posts.
 *
 *   php artisan db:seed --class=OfficialContentSeeder
 *
 * Safe to run again: accounts are matched by uid, sets by title (their
 * cards are replaced), posts by text. Nothing else is touched, and
 * GoLiveSeeder keeps these (their uid starts with "official_").
 */
class OfficialContentSeeder extends Seeder
{
    /** uid => [name, bio, initials colour] */
    private const ACCOUNTS = [
        'official_team'       => ['Ilays Team', 'Official account of Ilays 💙 Tips, updates and general knowledge.', '0A092D'],
        'official_science'    => ['Ilays Science', 'Biology, Chemistry and Physics for your exams 🔬', '22C55E'],
        'official_maths'      => ['Ilays Maths', 'Formulas, terms and tricks for Maths ➗', '4255FF'],
        'official_languages'  => ['Ilays Languages', 'English and Arabic, one card at a time 🗣️', 'F97316'],
        'official_humanities' => ['Ilays Humanities', 'History and Geography made simple 🌍', '7B61FF'],
        'official_islamic'    => ['Ilays Islamic Studies', 'Islamic Studies essentials 🕌', '14B8A6'],
    ];

    /** App name from the app_name config (QalinUp), used in names and posts. */
    private string $brand = 'QalinUp';

    public function run(): void
    {
        $this->brand = trim((string) Config::get('app_name')) ?: 'QalinUp';

        $users = DB::transaction(fn () => $this->seedAccounts());

        $sets = 0;
        $cards = 0;
        foreach ($this->sets() as [$uid, $title, $description, $topics, $items]) {
            $this->upsertSet($users[$uid], $title, $description, $topics, $items);
            $sets++;
            $cards += count($items);
        }

        $posts = $this->seedPosts($users);

        Cache::flush();
        $this->command?->info("✅ Official content: " . count($users) . " accounts, {$sets} sets, {$cards} cards, {$posts} posts.");
    }

    // ------------------------------------------------------------------

    private function seedAccounts(): array
    {
        $users = [];
        foreach (self::ACCOUNTS as $uid => [$name, $bio, $color]) {
            $name = $this->b($name);
            $bio = $this->b($bio);
            $initials = collect(explode(' ', $name))->map(fn ($w) => $w[0])->take(2)->implode('');

            $user = User::firstOrNew(['uid' => $uid]);
            $user->forceFill([
                'name'        => $name,
                'email'       => $user->email ?? Str::slug($name) . '@kulmiss.com',
                'password'    => $user->password ?? Hash::make(Str::random(40)),
                'photo'       => "https://api.dicebear.com/9.x/initials/png?seed={$initials}&backgroundColor={$color}&size=128&fontWeight=700",
                'description' => $bio,
                'status'      => true,
                'is_admin'    => false, // admins are hidden from the public
            ]);
            if (Schema::hasColumn('users', 'onboarded_at') && !$user->onboarded_at) {
                $user->onboarded_at = now();
            }
            if (Schema::hasColumn('users', 'last_active_at')) {
                $user->last_active_at = now();
            }
            $user->save();
            $users[$uid] = $user;
        }

        return $users;
    }

    private function upsertSet(User $user, string $title, string $description, array $topics, array $items): void
    {
        DB::transaction(function () use ($user, $title, $description, $topics, $items) {
            $set = StudySet::withTrashed()->firstOrNew(['user_id' => $user->id, 'title' => $title]);
            $set->forceFill([
                'description' => $description,
                'visible_to'  => 'everyone',
                'editable_by' => 'just_me',
                'deleted_at'  => null,
            ])->save();

            // Fresh cards every run, so edits here reach the app.
            $set->flashcards()->delete();
            foreach (array_values($items) as $pos => [$term, $definition]) {
                Flashcard::create([
                    'study_set_id' => $set->id,
                    'term'         => $term,
                    'definition'   => $definition,
                    'position'     => $pos,
                ]);
            }

            $set->topics()->sync($this->topicIds($topics));
        });
    }

    private function topicIds(array $names): array
    {
        return collect($names)->map(fn ($name) => Topic::firstOrCreate(
            ['slug' => Str::slug($name)],
            ['name' => $name, 'is_active' => true],
        )->id)->all();
    }

    private function seedPosts(array $users): int
    {
        $posts = [
            ['official_team', ['Motivation', 'Study Tips'],
                "Welcome to Ilays! 👋\n\nWe've added free flashcard sets for Biology, Chemistry, Physics, Maths, English, Arabic, History, Geography, Islamic Studies and more.\n\nOpen any set and try Match, Test or Speed Round. Save the ones you like and study a little every day. You've got this 💪"],
            ['official_team', ['Study Tips', 'Exam Tips'],
                "3 habits that actually work before exams 📚\n\n1️⃣ Study in short sessions (25 minutes, then a 5 minute break).\n2️⃣ Test yourself instead of re-reading. Flashcards and Test mode are perfect for this.\n3️⃣ Come back to the same cards after 1 day, 3 days and 1 week.\n\nWhich one will you try today?"],
            ['official_science', ['Biology', 'National Exam'],
                "New: Cell Biology, Human Body Systems and Genetics sets are live 🧬\n\nStart with Cell Biology: it's the base for everything else in Biology."],
            ['official_maths', ['Maths', 'Notes'],
                "Forgot a formula? 🤔\n\nOur Algebra & Geometry Formulas set has the ones that come up again and again: area, volume, Pythagoras, the quadratic formula and more. Play Match with it to lock them in."],
            ['official_languages', ['English'],
                "Irregular verbs are always in the English exam ✍️\n\ngo → went → gone\nwrite → wrote → written\n\nWe made a set with the 30 most common ones. Try Speed Round and see how fast you are!"],
            ['official_humanities', ['History', 'Geography'],
                "Did you know? 🇸🇴 Somalia has the longest coastline of any country on mainland Africa.\n\nFind more facts like this in Geography of Africa and Somali History: Key Dates."],
            ['official_islamic', ['Islamic Studies'],
                "Our Islamic Studies Essentials and Prophets in the Quran sets are ready 🌙\n\nPerfect for quick revision before class."],
        ];

        $n = 0;
        foreach ($posts as $i => [$uid, $topics, $body]) {
            $body = $this->b($body);
            $post = Post::firstOrNew(['user_id' => $users[$uid]->id, 'body' => $body]);
            if (!$post->exists) {
                $post->forceFill([
                    'visible_to' => 'everyone',
                    // Spread out a little so the feed doesn't look bulk-posted.
                    'created_at' => now()->subHours((count($posts) - $i) * 5),
                    'updated_at' => now()->subHours((count($posts) - $i) * 5),
                ])->save();
            }
            $post->topics()->sync($this->topicIds($topics));
            $n++;
        }

        return $n;
    }

    /** "Ilays" placeholder in the text below → the real app name. */
    private function b(string $text): string
    {
        return str_replace('Ilays', $this->brand, $text);
    }

    // ------------------------------------------------------------------
    // Content: [account uid, title, description, topics, [[term, definition], ...]]
    // ------------------------------------------------------------------

    private function sets(): array
    {
        return [
            // ======================= SCIENCE =======================
            ['official_science', 'Cell Biology: Structure & Function',
                'Organelles, cell types and transport across the membrane. The foundation of Biology.',
                ['Biology', 'National Exam'], [
                ['Cell', 'The basic unit of structure and function in all living things'],
                ['Nucleus', 'Controls the cell\'s activities and contains genetic material (DNA)'],
                ['Cell membrane', 'Thin layer around the cell that controls what enters and leaves'],
                ['Cytoplasm', 'Jelly-like fluid where most chemical reactions of the cell take place'],
                ['Mitochondria', 'Site of aerobic respiration; releases energy for the cell'],
                ['Ribosome', 'Small structure where proteins are made'],
                ['Chloroplast', 'Organelle in plant cells where photosynthesis happens; contains chlorophyll'],
                ['Cell wall', 'Rigid outer layer of plant cells made of cellulose; gives support and shape'],
                ['Vacuole', 'Fluid-filled sac; large and permanent in plant cells, filled with cell sap'],
                ['Endoplasmic reticulum (ER)', 'Network of membranes that transports materials; rough ER has ribosomes'],
                ['Golgi apparatus', 'Modifies, packages and sends out proteins and other substances'],
                ['Lysosome', 'Contains digestive enzymes that break down waste and worn-out parts'],
                ['Chlorophyll', 'Green pigment that absorbs light energy for photosynthesis'],
                ['Prokaryotic cell', 'Cell with no true nucleus, e.g. bacteria'],
                ['Eukaryotic cell', 'Cell with a true nucleus enclosed by a membrane, e.g. plant and animal cells'],
                ['Tissue', 'A group of similar cells working together to do one job'],
                ['Organ', 'A group of different tissues working together, e.g. the heart'],
                ['Organ system', 'A group of organs working together, e.g. the digestive system'],
                ['Diffusion', 'Movement of particles from a high to a low concentration'],
                ['Osmosis', 'Movement of water across a partially permeable membrane from a dilute to a concentrated solution'],
                ['Active transport', 'Movement of substances against a concentration gradient, using energy'],
                ['Partially permeable membrane', 'A membrane that lets some molecules pass through but not others'],
                ['Mitosis', 'Cell division that makes two identical cells; used for growth and repair'],
                ['Meiosis', 'Cell division that makes four gametes, each with half the number of chromosomes'],
                ['Specialised cell', 'A cell with a special structure for its function, e.g. red blood cell, root hair cell'],
                ['Root hair cell', 'Long thin extension that increases surface area to absorb water and minerals'],
                ['Red blood cell', 'Carries oxygen using haemoglobin; has no nucleus and a biconcave shape'],
                ['Enzyme', 'A protein that speeds up chemical reactions in living things (biological catalyst)'],
                ['Plant vs animal cell', 'Only plant cells have a cell wall, chloroplasts and a large permanent vacuole'],
                ['Magnification formula', 'Magnification = image size ÷ actual size'],
            ]],

            ['official_science', 'Human Body Systems',
                'Digestion, breathing, blood, nerves and more. What each part does and why it matters.',
                ['Biology'], [
                ['Digestion', 'Breaking down large food molecules into small soluble ones the body can absorb'],
                ['Mouth', 'Teeth break food up; saliva contains amylase that starts digesting starch'],
                ['Oesophagus', 'Tube that carries food from the mouth to the stomach by peristalsis'],
                ['Peristalsis', 'Waves of muscle contraction that push food along the gut'],
                ['Stomach', 'Mixes food with acid and the enzyme pepsin to start digesting proteins'],
                ['Small intestine', 'Where most digestion finishes and nutrients are absorbed through villi'],
                ['Villi', 'Finger-like folds in the small intestine that increase surface area for absorption'],
                ['Large intestine', 'Absorbs water from undigested food'],
                ['Liver', 'Makes bile, stores glycogen and breaks down toxins'],
                ['Bile', 'Made in the liver; breaks fats into small droplets (emulsification)'],
                ['Pancreas', 'Makes digestive enzymes and the hormones insulin and glucagon'],
                ['Heart', 'Muscular organ that pumps blood around the body'],
                ['Artery', 'Carries blood away from the heart; thick muscular walls, high pressure'],
                ['Vein', 'Carries blood back to the heart; has valves to stop backflow'],
                ['Capillary', 'Tiny vessel with walls one cell thick, where substances are exchanged'],
                ['Plasma', 'Liquid part of blood that carries dissolved food, hormones and waste'],
                ['White blood cell', 'Defends the body against pathogens'],
                ['Platelets', 'Cell fragments that help blood to clot'],
                ['Lungs', 'Organs where oxygen enters the blood and carbon dioxide leaves it'],
                ['Alveoli', 'Tiny air sacs in the lungs where gas exchange happens'],
                ['Diaphragm', 'Sheet of muscle under the lungs that helps with breathing'],
                ['Aerobic respiration', 'Glucose + oxygen → carbon dioxide + water (+ energy)'],
                ['Anaerobic respiration (humans)', 'Glucose → lactic acid (+ a little energy), without oxygen'],
                ['Kidneys', 'Filter the blood, remove urea and control water balance'],
                ['Neuron', 'A nerve cell that carries electrical impulses'],
                ['Reflex action', 'A fast, automatic response that does not involve conscious thought'],
                ['Brain', 'Controls the body and processes information from the senses'],
                ['Hormone', 'Chemical messenger carried in the blood to a target organ'],
                ['Insulin', 'Hormone that lowers blood glucose level'],
                ['Skeleton', 'Supports the body, protects organs and allows movement with muscles'],
            ]],

            ['official_science', 'Genetics & Inheritance',
                'DNA, genes, alleles and how traits pass from parents to children.',
                ['Biology', 'National Exam'], [
                ['DNA', 'Molecule that carries genetic information; a double helix'],
                ['Gene', 'A section of DNA that codes for a particular protein or characteristic'],
                ['Chromosome', 'Long, coiled strand of DNA found in the nucleus'],
                ['Number of chromosomes in human body cells', '46 (23 pairs)'],
                ['Gamete', 'Sex cell (sperm or egg) with half the normal number of chromosomes'],
                ['Allele', 'A different version of the same gene'],
                ['Dominant allele', 'Allele that is always expressed if present (capital letter, e.g. B)'],
                ['Recessive allele', 'Allele expressed only when two copies are present (small letter, e.g. b)'],
                ['Homozygous', 'Having two identical alleles for a gene, e.g. BB or bb'],
                ['Heterozygous', 'Having two different alleles for a gene, e.g. Bb'],
                ['Genotype', 'The alleles an organism has, e.g. Bb'],
                ['Phenotype', 'The physical characteristic that shows, e.g. brown eyes'],
                ['Punnett square', 'Diagram used to predict the possible offspring of a cross'],
                ['Bb × Bb offspring ratio', '3 dominant : 1 recessive'],
                ['Sex chromosomes (female)', 'XX'],
                ['Sex chromosomes (male)', 'XY'],
                ['Mutation', 'A random change in the DNA'],
                ['Variation', 'Differences between individuals of the same species'],
                ['Inherited variation', 'Differences caused by genes, e.g. blood group'],
                ['Environmental variation', 'Differences caused by surroundings, e.g. a scar or language spoken'],
                ['Natural selection', 'Individuals best suited to their environment survive and pass on their genes'],
                ['Evolution', 'Gradual change in species over many generations'],
                ['Gregor Mendel', 'Scientist known as the father of genetics; worked with pea plants'],
                ['Sexual reproduction', 'Two parents; offspring are genetically different'],
                ['Asexual reproduction', 'One parent; offspring are genetically identical (clones)'],
            ]],

            ['official_science', 'Periodic Table: First 20 Elements',
                'Names, symbols and key facts for elements 1–20, plus the main groups.',
                ['Chemistry', 'National Exam'], [
                ['H', 'Hydrogen (1): lightest element'],
                ['He', 'Helium (2): noble gas'],
                ['Li', 'Lithium (3): alkali metal'],
                ['Be', 'Beryllium (4)'],
                ['B', 'Boron (5)'],
                ['C', 'Carbon (6): basis of all living things'],
                ['N', 'Nitrogen (7): about 78% of the air'],
                ['O', 'Oxygen (8): about 21% of the air; needed for burning'],
                ['F', 'Fluorine (9): most reactive halogen'],
                ['Ne', 'Neon (10): noble gas used in signs'],
                ['Na', 'Sodium (11): alkali metal; symbol from Latin "natrium"'],
                ['Mg', 'Magnesium (12): burns with a bright white flame'],
                ['Al', 'Aluminium (13): light metal that resists corrosion'],
                ['Si', 'Silicon (14): used in computer chips'],
                ['P', 'Phosphorus (15)'],
                ['S', 'Sulfur (16): yellow non-metal'],
                ['Cl', 'Chlorine (17): halogen used to clean water'],
                ['Ar', 'Argon (18): noble gas'],
                ['K', 'Potassium (19): alkali metal; symbol from Latin "kalium"'],
                ['Ca', 'Calcium (20): found in bones and teeth'],
                ['Group 1', 'Alkali metals: soft, very reactive, react with water to make alkalis'],
                ['Group 7', 'Halogens: reactive non-metals'],
                ['Group 0 (18)', 'Noble gases: unreactive because their outer shell is full'],
                ['Atomic number', 'Number of protons in an atom'],
                ['Mass number', 'Number of protons + neutrons in an atom'],
            ]],

            ['official_science', 'Chemical Reactions, Acids & Bases',
                'Key words and reactions you must know: from pH to neutralisation.',
                ['Chemistry'], [
                ['Element', 'A substance made of only one type of atom'],
                ['Compound', 'Two or more elements chemically joined together'],
                ['Mixture', 'Two or more substances mixed but not chemically joined'],
                ['Atom', 'The smallest particle of an element'],
                ['Proton', 'Positive particle in the nucleus'],
                ['Neutron', 'Particle with no charge in the nucleus'],
                ['Electron', 'Negative particle that moves around the nucleus in shells'],
                ['Ion', 'An atom or group of atoms with an electric charge'],
                ['Ionic bond', 'Attraction between oppositely charged ions; metal + non-metal'],
                ['Covalent bond', 'A shared pair of electrons between two non-metal atoms'],
                ['Acid', 'Substance with pH below 7; turns blue litmus red'],
                ['Base / alkali', 'Substance with pH above 7; an alkali is a base that dissolves in water'],
                ['pH 7', 'Neutral, e.g. pure water'],
                ['Indicator', 'Substance that changes colour in acids and alkalis, e.g. litmus'],
                ['Neutralisation', 'Acid + base → salt + water'],
                ['Acid + metal', '→ salt + hydrogen'],
                ['Acid + carbonate', '→ salt + water + carbon dioxide'],
                ['Test for hydrogen', 'Burning splint gives a squeaky pop'],
                ['Test for oxygen', 'Relights a glowing splint'],
                ['Test for carbon dioxide', 'Turns limewater milky (cloudy)'],
                ['Exothermic reaction', 'Gives out heat energy, e.g. burning'],
                ['Endothermic reaction', 'Takes in heat energy, e.g. thermal decomposition'],
                ['Catalyst', 'Speeds up a reaction without being used up'],
                ['Oxidation', 'Gain of oxygen (or loss of electrons)'],
                ['Reduction', 'Loss of oxygen (or gain of electrons)'],
                ['Hydrochloric acid', 'HCl'],
                ['Sulfuric acid', 'H₂SO₄'],
            ]],

            ['official_science', 'Physics: Formulas & Units',
                'The equations that come up in every Physics paper, with their SI units.',
                ['Physics', 'National Exam'], [
                ['Speed', 'speed = distance ÷ time (m/s)'],
                ['Acceleration', 'a = (v − u) ÷ t (m/s²)'],
                ['Force (Newton\'s 2nd law)', 'F = m × a (newtons, N)'],
                ['Weight', 'W = m × g (g ≈ 10 N/kg on Earth)'],
                ['Density', 'density = mass ÷ volume (kg/m³)'],
                ['Pressure', 'P = F ÷ A (pascals, Pa)'],
                ['Work done', 'W = F × d (joules, J)'],
                ['Power', 'P = work done ÷ time (watts, W)'],
                ['Kinetic energy', 'KE = ½ m v²'],
                ['Gravitational potential energy', 'GPE = m × g × h'],
                ['Momentum', 'p = m × v (kg m/s)'],
                ['Ohm\'s law', 'V = I × R'],
                ['Electrical power', 'P = V × I'],
                ['Charge', 'Q = I × t (coulombs, C)'],
                ['Wave speed', 'v = f × λ'],
                ['Frequency', 'Number of waves per second (hertz, Hz)'],
                ['Efficiency', 'useful energy out ÷ total energy in × 100%'],
                ['Moment of a force', 'moment = force × perpendicular distance from pivot (N m)'],
                ['Unit of current', 'Ampere (A)'],
                ['Unit of potential difference', 'Volt (V)'],
                ['Unit of resistance', 'Ohm (Ω)'],
                ['Unit of energy', 'Joule (J)'],
                ['Unit of temperature (SI)', 'Kelvin (K)'],
                ['Speed of light', 'About 300,000,000 m/s (3 × 10⁸ m/s)'],
                ['Hooke\'s law', 'F = k × x (force = spring constant × extension)'],
            ]],

            ['official_science', 'Physics: Forces, Energy & Waves',
                'Definitions and ideas behind the formulas: motion, energy, electricity and waves.',
                ['Physics'], [
                ['Scalar', 'A quantity with size only, e.g. speed, mass, energy'],
                ['Vector', 'A quantity with size and direction, e.g. velocity, force'],
                ['Velocity', 'Speed in a given direction'],
                ['Newton\'s 1st law', 'An object stays still or keeps moving at the same velocity unless a force acts on it'],
                ['Newton\'s 3rd law', 'Every action has an equal and opposite reaction'],
                ['Friction', 'Force that opposes motion between surfaces'],
                ['Gravity', 'Force of attraction between masses'],
                ['Mass vs weight', 'Mass is the amount of matter (kg); weight is the force of gravity on it (N)'],
                ['Conservation of energy', 'Energy cannot be created or destroyed, only changed from one form to another'],
                ['Renewable energy', 'Energy that will not run out, e.g. solar, wind, hydro'],
                ['Non-renewable energy', 'Energy that will run out, e.g. coal, oil, natural gas'],
                ['Conduction', 'Heat transfer through a solid by vibrating particles'],
                ['Convection', 'Heat transfer in liquids and gases by moving currents'],
                ['Radiation (heat)', 'Heat transfer by infrared waves; needs no medium'],
                ['Conductor', 'Material that lets electricity or heat pass easily, e.g. copper'],
                ['Insulator', 'Material that does not let electricity or heat pass easily, e.g. plastic'],
                ['Series circuit', 'One path for current; same current everywhere'],
                ['Parallel circuit', 'More than one path; same voltage across each branch'],
                ['Transverse wave', 'Vibrations are at right angles to the direction of travel, e.g. light'],
                ['Longitudinal wave', 'Vibrations are along the direction of travel, e.g. sound'],
                ['Amplitude', 'Maximum height of a wave from its rest position'],
                ['Wavelength', 'Distance from one crest to the next'],
                ['Reflection', 'A wave bouncing off a surface'],
                ['Refraction', 'A wave changing direction as it changes speed in a new medium'],
                ['Sound cannot travel through', 'A vacuum (it needs particles)'],
            ]],

            // ======================= MATHS =======================
            ['official_maths', 'Algebra & Geometry Formulas',
                'Area, volume, Pythagoras, the quadratic formula and more. All in one place.',
                ['Maths', 'National Exam'], [
                ['Area of a rectangle', 'length × width'],
                ['Area of a triangle', '½ × base × height'],
                ['Area of a circle', 'πr²'],
                ['Circumference of a circle', '2πr (or πd)'],
                ['Area of a trapezium', '½ (a + b) × h'],
                ['Area of a parallelogram', 'base × perpendicular height'],
                ['Volume of a cuboid', 'length × width × height'],
                ['Volume of a cylinder', 'πr²h'],
                ['Volume of a cone', '⅓ πr²h'],
                ['Volume of a sphere', '⁴⁄₃ πr³'],
                ['Pythagoras\' theorem', 'a² + b² = c² (c is the hypotenuse)'],
                ['Quadratic formula', 'x = (−b ± √(b² − 4ac)) ÷ 2a'],
                ['Gradient of a line', '(y₂ − y₁) ÷ (x₂ − x₁)'],
                ['Equation of a straight line', 'y = mx + c (m = gradient, c = y-intercept)'],
                ['Angles in a triangle', 'Add up to 180°'],
                ['Angles in a quadrilateral', 'Add up to 360°'],
                ['Angles on a straight line', 'Add up to 180°'],
                ['Sum of interior angles of a polygon', '(n − 2) × 180°'],
                ['SOH', 'sin θ = opposite ÷ hypotenuse'],
                ['CAH', 'cos θ = adjacent ÷ hypotenuse'],
                ['TOA', 'tan θ = opposite ÷ adjacent'],
                ['(a + b)²', 'a² + 2ab + b²'],
                ['(a − b)²', 'a² − 2ab + b²'],
                ['a² − b²', '(a + b)(a − b)'],
                ['Simple interest', 'I = P × R × T ÷ 100'],
                ['Percentage change', '(change ÷ original) × 100'],
                ['Mean', 'Sum of values ÷ number of values'],
                ['Distance between two points', '√((x₂ − x₁)² + (y₂ − y₁)²)'],
                ['Midpoint of a line', '((x₁ + x₂) ÷ 2, (y₁ + y₂) ÷ 2)'],
                ['Probability', 'Number of favourable outcomes ÷ total number of outcomes'],
            ]],

            ['official_maths', 'Maths Key Terms',
                'The words behind the questions: know exactly what you\'re being asked.',
                ['Maths'], [
                ['Integer', 'A whole number, positive, negative or zero'],
                ['Prime number', 'A number with exactly two factors: 1 and itself (e.g. 2, 3, 5, 7)'],
                ['Factor', 'A number that divides exactly into another number'],
                ['Multiple', 'The result of multiplying a number by an integer'],
                ['HCF', 'Highest Common Factor: the biggest factor two numbers share'],
                ['LCM', 'Lowest Common Multiple: the smallest multiple two numbers share'],
                ['Square number', 'A number multiplied by itself, e.g. 1, 4, 9, 16'],
                ['Rational number', 'A number that can be written as a fraction a/b'],
                ['Irrational number', 'A number that cannot be written as a fraction, e.g. π, √2'],
                ['Reciprocal', '1 divided by the number, e.g. the reciprocal of 4 is ¼'],
                ['Coefficient', 'The number in front of a variable, e.g. 5 in 5x'],
                ['Expression', 'A group of terms with no equals sign, e.g. 3x + 2'],
                ['Equation', 'A statement with an equals sign that can be solved'],
                ['Inequality', 'A statement using <, >, ≤ or ≥'],
                ['Median', 'The middle value when data is in order'],
                ['Mode', 'The value that appears most often'],
                ['Range', 'Highest value − lowest value'],
                ['Hypotenuse', 'The longest side of a right-angled triangle, opposite the right angle'],
                ['Perpendicular', 'At right angles (90°) to each other'],
                ['Parallel lines', 'Lines that never meet and are always the same distance apart'],
                ['Acute angle', 'Less than 90°'],
                ['Obtuse angle', 'Between 90° and 180°'],
                ['Reflex angle', 'Between 180° and 360°'],
                ['Radius', 'Distance from the centre of a circle to its edge'],
                ['Diameter', 'Distance across a circle through its centre (2 × radius)'],
            ]],

            // ======================= LANGUAGES =======================
            ['official_languages', 'English Vocabulary for Exams',
                'Useful academic words with clear meanings. Great for essays and comprehension.',
                ['English', 'National Exam'], [
                ['Analyse', 'To examine something in detail to understand it'],
                ['Evaluate', 'To judge how good or important something is'],
                ['Significant', 'Important or large enough to be noticed'],
                ['Consequence', 'A result of an action'],
                ['Essential', 'Absolutely necessary'],
                ['Evidence', 'Facts or information that show something is true'],
                ['Contrast', 'A clear difference between two things'],
                ['Approximately', 'Close to an exact number, but not exactly'],
                ['Benefit', 'An advantage or good result'],
                ['Achieve', 'To succeed in doing something after effort'],
                ['Determine', 'To find out or decide'],
                ['Obvious', 'Easy to see or understand'],
                ['Reluctant', 'Not willing to do something'],
                ['Diligent', 'Hard-working and careful'],
                ['Curious', 'Wanting to know or learn about something'],
                ['Generous', 'Happy to give time, money or help to others'],
                ['Persuade', 'To make someone agree or do something by giving reasons'],
                ['Summarise', 'To give the main points briefly'],
                ['Predict', 'To say what will happen in the future'],
                ['Emphasise', 'To show that something is especially important'],
                ['Variety', 'A number of different types of things'],
                ['Improve', 'To make or become better'],
                ['Opportunity', 'A chance to do something'],
                ['Responsibility', 'A duty to take care of something or someone'],
                ['Community', 'A group of people living in the same area or sharing interests'],
                ['Environment', 'The natural world around us'],
                ['Knowledge', 'Information and understanding gained through learning'],
                ['Independent', 'Not needing help or control from others'],
                ['Confident', 'Feeling sure about yourself and your abilities'],
                ['Patient', 'Able to wait calmly without getting annoyed'],
            ]],

            ['official_languages', 'English Irregular Verbs',
                'The 30 most common irregular verbs: base → past simple · past participle.',
                ['English'], [
                ['be', 'was / were · been'],
                ['begin', 'began · begun'],
                ['break', 'broke · broken'],
                ['bring', 'brought · brought'],
                ['buy', 'bought · bought'],
                ['choose', 'chose · chosen'],
                ['come', 'came · come'],
                ['do', 'did · done'],
                ['drink', 'drank · drunk'],
                ['eat', 'ate · eaten'],
                ['fall', 'fell · fallen'],
                ['find', 'found · found'],
                ['forget', 'forgot · forgotten'],
                ['give', 'gave · given'],
                ['go', 'went · gone'],
                ['have', 'had · had'],
                ['know', 'knew · known'],
                ['leave', 'left · left'],
                ['make', 'made · made'],
                ['meet', 'met · met'],
                ['run', 'ran · run'],
                ['say', 'said · said'],
                ['see', 'saw · seen'],
                ['speak', 'spoke · spoken'],
                ['take', 'took · taken'],
                ['teach', 'taught · taught'],
                ['think', 'thought · thought'],
                ['understand', 'understood · understood'],
                ['write', 'wrote · written'],
                ['wake', 'woke · woken'],
            ]],

            ['official_languages', 'English Idioms & Phrases',
                'Everyday English expressions and what they really mean.',
                ['English'], [
                ['Break the ice', 'To start a conversation in an awkward situation'],
                ['Hit the books', 'To study hard'],
                ['Piece of cake', 'Something very easy'],
                ['Under the weather', 'Feeling a little ill'],
                ['Once in a blue moon', 'Very rarely'],
                ['Cost an arm and a leg', 'To be very expensive'],
                ['Better late than never', 'It is better to do something late than not at all'],
                ['Practice makes perfect', 'Doing something again and again makes you good at it'],
                ['On the same page', 'Agreeing or understanding each other'],
                ['Burn the midnight oil', 'To work or study late into the night'],
                ['A blessing in disguise', 'Something that seems bad at first but turns out good'],
                ['Keep an eye on', 'To watch or look after something'],
                ['Hit the nail on the head', 'To say exactly the right thing'],
                ['Call it a day', 'To stop working for the day'],
                ['Get the hang of', 'To learn how to do something'],
                ['Learn by heart', 'To memorise completely'],
                ['In the long run', 'Over a long period of time; eventually'],
                ['Make up your mind', 'To decide'],
                ['Take it easy', 'To relax and not work too hard'],
                ['The ball is in your court', 'It is your turn to decide or act'],
                ['Actions speak louder than words', 'What you do matters more than what you say'],
                ['Every cloud has a silver lining', 'Something good can come from a bad situation'],
                ['Give someone a hand', 'To help someone'],
                ['Last but not least', 'The last one mentioned is just as important'],
                ['Time flies', 'Time passes very quickly'],
            ]],

            ['official_languages', 'Arabic: Everyday Words',
                'Common Arabic words with their English meaning: greetings, school and daily life.',
                ['Arabic'], [
                ['السلام عليكم', 'Peace be upon you (greeting)'],
                ['شكراً', 'Thank you'],
                ['نعم', 'Yes'],
                ['لا', 'No'],
                ['من فضلك', 'Please'],
                ['كتاب', 'Book'],
                ['قلم', 'Pen'],
                ['مدرسة', 'School'],
                ['معلّم', 'Teacher (male)'],
                ['طالب', 'Student (male)'],
                ['بيت', 'House / home'],
                ['ماء', 'Water'],
                ['خبز', 'Bread'],
                ['شمس', 'Sun'],
                ['قمر', 'Moon'],
                ['أب', 'Father'],
                ['أم', 'Mother'],
                ['أخ', 'Brother'],
                ['أخت', 'Sister'],
                ['صديق', 'Friend'],
                ['كبير', 'Big'],
                ['صغير', 'Small'],
                ['جميل', 'Beautiful'],
                ['اليوم', 'Today'],
                ['غداً', 'Tomorrow'],
            ]],

            // ======================= HUMANITIES =======================
            ['official_humanities', 'Somali History: Key Dates',
                'The events and people that shaped modern Somalia.',
                ['History', 'National Exam'], [
                ['26 June 1960', 'British Somaliland gains independence'],
                ['1 July 1960', 'Italian Somaliland gains independence and unites with the north to form the Somali Republic'],
                ['First President of Somalia', 'Aden Abdullah Osman Daar (1960–1967)'],
                ['Capital of Somalia', 'Mogadishu (Muqdisho)'],
                ['Somali Youth League (SYL)', 'Main nationalist party; founded as the Somali Youth Club in 1943'],
                ['Somali flag', 'Light blue with a white five-pointed star; designed by Mohammed Awale Liban in 1954'],
                ['Meaning of the five points of the star', 'The five regions where Somali people live'],
                ['Sayyid Mohammed Abdullah Hassan', 'Leader of the Dervish movement that resisted colonial rule (1899–1920)'],
                ['21 October 1969', 'Military coup; Mohamed Siad Barre takes power'],
                ['21 October 1972', 'Somali becomes the official written language using the Latin script'],
                ['1974', 'Somalia joins the Arab League'],
                ['1977–1978', 'Ogaden War between Somalia and Ethiopia'],
                ['1991', 'Fall of the Siad Barre government'],
                ['2012', 'Federal Government of Somalia is formed; new provisional constitution adopted'],
                ['2024', 'Somalia becomes a member of the East African Community (EAC)'],
                ['Independence Day (Somalia)', 'Celebrated on 1 July'],
                ['Somali currency', 'Somali shilling'],
                ['Official languages of Somalia', 'Somali and Arabic'],
                ['Two main rivers of Somalia', 'Juba and Shabelle'],
                ['Somalia\'s location', 'The Horn of Africa, on the Indian Ocean and the Gulf of Aden'],
            ]],

            ['official_humanities', 'World Capitals',
                'Capitals of countries in Africa, the Middle East and around the world.',
                ['Geography'], [
                ['Somalia', 'Mogadishu'],
                ['Kenya', 'Nairobi'],
                ['Ethiopia', 'Addis Ababa'],
                ['Djibouti', 'Djibouti'],
                ['Eritrea', 'Asmara'],
                ['Uganda', 'Kampala'],
                ['Tanzania', 'Dodoma'],
                ['Rwanda', 'Kigali'],
                ['Sudan', 'Khartoum'],
                ['Egypt', 'Cairo'],
                ['Nigeria', 'Abuja'],
                ['Ghana', 'Accra'],
                ['Morocco', 'Rabat'],
                ['Algeria', 'Algiers'],
                ['Saudi Arabia', 'Riyadh'],
                ['United Arab Emirates', 'Abu Dhabi'],
                ['Qatar', 'Doha'],
                ['Oman', 'Muscat'],
                ['Yemen', 'Sana\'a'],
                ['Turkey', 'Ankara'],
                ['Pakistan', 'Islamabad'],
                ['India', 'New Delhi'],
                ['China', 'Beijing'],
                ['Japan', 'Tokyo'],
                ['Malaysia', 'Kuala Lumpur'],
                ['United Kingdom', 'London'],
                ['Germany', 'Berlin'],
                ['United States', 'Washington, D.C.'],
                ['Canada', 'Ottawa'],
                ['Australia', 'Canberra'],
            ]],

            ['official_humanities', 'Geography of Africa',
                'Rivers, deserts, mountains and records across the continent.',
                ['Geography', 'National Exam'], [
                ['Longest river in Africa', 'The Nile'],
                ['Largest country in Africa (by area)', 'Algeria'],
                ['Highest mountain in Africa', 'Mount Kilimanjaro, Tanzania (about 5,895 m)'],
                ['Largest lake in Africa', 'Lake Victoria'],
                ['Largest hot desert in the world', 'The Sahara'],
                ['Country with the longest coastline on mainland Africa', 'Somalia'],
                ['Most populous country in Africa', 'Nigeria'],
                ['Number of countries in Africa', '54'],
                ['Horn of Africa countries', 'Somalia, Ethiopia, Djibouti and Eritrea'],
                ['Great Rift Valley', 'Long valley formed by tectonic plates moving apart, running through East Africa'],
                ['Kalahari', 'Large semi-arid desert in southern Africa'],
                ['Congo River', 'Deepest river in the world; flows through Central Africa'],
                ['Victoria Falls', 'Large waterfall on the Zambezi River (Zambia–Zimbabwe)'],
                ['Strait of Gibraltar', 'Narrow sea passage separating Africa (Morocco) from Europe (Spain)'],
                ['Suez Canal', 'Canal in Egypt joining the Mediterranean Sea and the Red Sea'],
                ['Bab-el-Mandeb', 'Strait between Djibouti/Eritrea and Yemen joining the Red Sea and the Gulf of Aden'],
                ['Equator in Africa passes through', 'Countries including Kenya, Uganda, DR Congo, Gabon and Somalia'],
                ['Savanna', 'Grassland with scattered trees; common in East Africa'],
                ['Tropical rainforest', 'Hot, wet forest near the equator, e.g. the Congo Basin'],
                ['Monsoon winds (Somalia)', 'Seasonal winds: Gu (spring rains) and Deyr (autumn rains)'],
                ['Lake Chad', 'Large shallow lake shared by Chad, Cameroon, Niger and Nigeria'],
                ['Atlas Mountains', 'Mountain range in north-west Africa (Morocco, Algeria, Tunisia)'],
                ['Madagascar', 'Largest island in Africa'],
                ['Indian Ocean', 'Ocean on Africa\'s east coast'],
                ['Atlantic Ocean', 'Ocean on Africa\'s west coast'],
            ]],

            // ======================= ISLAMIC STUDIES =======================
            ['official_islamic', 'Islamic Studies Essentials',
                'Pillars, articles of faith and key facts about the Quran and early Islamic history.',
                ['Islamic Studies', 'National Exam'], [
                ['Five Pillars of Islam', 'Shahadah, Salah, Zakah, Sawm and Hajj'],
                ['Shahadah', 'Declaration of faith: there is no god but Allah, and Muhammad ﷺ is His Messenger'],
                ['Salah', 'The five daily prayers'],
                ['Five daily prayers', 'Fajr, Dhuhr, Asr, Maghrib and Isha'],
                ['Zakah', 'Obligatory charity given from savings to those in need'],
                ['Sawm', 'Fasting during the month of Ramadan'],
                ['Hajj', 'Pilgrimage to Makkah, required once in a lifetime for those able'],
                ['Six Articles of Faith', 'Belief in Allah, His angels, His books, His messengers, the Last Day and Qadr (divine decree)'],
                ['Number of surahs in the Quran', '114'],
                ['Longest surah', 'Surah Al-Baqarah'],
                ['Shortest surah', 'Surah Al-Kawthar'],
                ['First surah of the Quran', 'Surah Al-Fatihah'],
                ['First revelation', 'The first verses of Surah Al-Alaq, in the Cave of Hira'],
                ['Angel who brought revelation', 'Jibril (Gabriel)'],
                ['Month the Quran was first revealed', 'Ramadan'],
                ['Laylat al-Qadr', 'The Night of Decree, better than a thousand months; in the last ten nights of Ramadan'],
                ['Hijrah', 'Migration of the Prophet ﷺ from Makkah to Madinah in 622 CE; start of the Islamic calendar'],
                ['Battle of Badr', 'First major battle of the Muslims, in 2 AH'],
                ['First caliph', 'Abu Bakr As-Siddiq'],
                ['Second caliph', 'Umar ibn Al-Khattab'],
                ['Third caliph', 'Uthman ibn Affan'],
                ['Fourth caliph', 'Ali ibn Abi Talib'],
                ['Qiblah', 'Direction Muslims face in prayer: the Kaaba in Makkah'],
                ['Eid al-Fitr', 'Celebration at the end of Ramadan'],
                ['Eid al-Adha', 'Festival of sacrifice, during the days of Hajj'],
                ['Hadith', 'Recorded sayings, actions and approvals of the Prophet ﷺ'],
                ['Sunnah', 'The way and example of the Prophet ﷺ'],
                ['Wudu', 'Ritual washing before prayer'],
                ['Masjid al-Haram', 'The Sacred Mosque in Makkah, around the Kaaba'],
                ['Masjid an-Nabawi', 'The Prophet\'s Mosque in Madinah'],
            ]],

            ['official_islamic', 'Prophets in the Quran',
                'The 25 prophets named in the Quran, with one key fact about each.',
                ['Islamic Studies'], [
                ['Adam', 'The first human and first prophet'],
                ['Idris', 'Known for knowledge and patience; mentioned in Surah Maryam'],
                ['Nuh (Noah)', 'Built the ark; called his people for 950 years'],
                ['Hud', 'Sent to the people of \'Ad'],
                ['Salih', 'Sent to the people of Thamud; the miracle of the she-camel'],
                ['Ibrahim (Abraham)', 'Khalilullah (friend of Allah); rebuilt the Kaaba with Ismail'],
                ['Lut (Lot)', 'Nephew of Ibrahim; sent to the people of Sodom'],
                ['Ismail (Ishmael)', 'Son of Ibrahim; helped build the Kaaba'],
                ['Ishaq (Isaac)', 'Son of Ibrahim and father of Yaqub'],
                ['Yaqub (Jacob)', 'Also called Israel; father of Yusuf'],
                ['Yusuf (Joseph)', 'His story is told in full in Surah Yusuf; became a minister in Egypt'],
                ['Ayyub (Job)', 'Famous for his patience through great hardship'],
                ['Shu\'ayb', 'Sent to the people of Madyan; called for honest trade'],
                ['Musa (Moses)', 'Received the Tawrah; spoke directly with Allah'],
                ['Harun (Aaron)', 'Brother of Musa who helped him'],
                ['Dhul-Kifl', 'A righteous prophet mentioned among the patient'],
                ['Dawud (David)', 'Received the Zabur (Psalms); defeated Jalut (Goliath)'],
                ['Sulayman (Solomon)', 'Son of Dawud; could understand animals and command the wind'],
                ['Ilyas (Elijah)', 'Called his people away from worshipping the idol Ba\'l'],
                ['Al-Yasa\' (Elisha)', 'A prophet who followed Ilyas'],
                ['Yunus (Jonah)', 'Swallowed by a whale; his famous dua in its belly'],
                ['Zakariyya (Zechariah)', 'Father of Yahya; prayed for a child in old age'],
                ['Yahya (John)', 'Son of Zakariyya'],
                ['Isa (Jesus)', 'Received the Injil; born to Maryam without a father'],
                ['Muhammad ﷺ', 'The final prophet; received the Quran'],
            ]],

            // ======================= TEAM / GENERAL =======================
            ['official_team', 'General Knowledge Challenge',
                'Fun facts about science, the world and history. How many do you know?',
                ['Notes'], [
                ['Largest planet in our solar system', 'Jupiter'],
                ['Closest planet to the Sun', 'Mercury'],
                ['Planet known as the Red Planet', 'Mars'],
                ['Number of planets in the solar system', '8'],
                ['Largest ocean', 'The Pacific Ocean'],
                ['Largest continent', 'Asia'],
                ['Highest mountain in the world', 'Mount Everest (about 8,849 m)'],
                ['Longest river in the world', 'The Nile (some measurements say the Amazon)'],
                ['Hardest natural substance', 'Diamond'],
                ['Boiling point of water at sea level', '100 °C'],
                ['Freezing point of water', '0 °C'],
                ['Gas plants absorb from the air', 'Carbon dioxide'],
                ['Largest organ of the human body', 'The skin'],
                ['Number of bones in an adult human', '206'],
                ['Fastest land animal', 'The cheetah'],
                ['Largest animal on Earth', 'The blue whale'],
                ['Inventor of the telephone', 'Alexander Graham Bell'],
                ['Discoverer of penicillin', 'Alexander Fleming'],
                ['Scientist who described gravity and the laws of motion', 'Isaac Newton'],
                ['Father of algebra', 'Al-Khwarizmi'],
                ['Number of days in a leap year', '366'],
                ['Number of continents', '7'],
                ['Most spoken language in the world (native speakers)', 'Mandarin Chinese'],
                ['Chemical formula of water', 'H₂O'],
                ['Speed of sound in air', 'About 340 m/s'],
                ['Currency of Saudi Arabia', 'Saudi riyal'],
                ['Headquarters of the African Union', 'Addis Ababa, Ethiopia'],
                ['Headquarters of the United Nations', 'New York City, USA'],
                ['Number of players in a football team on the pitch', '11'],
                ['Hottest planet in the solar system', 'Venus'],
            ]],

            ['official_team', 'Computer Basics & ICT',
                'Hardware, software, the internet and staying safe online.',
                ['Computer Studies'], [
                ['Hardware', 'The physical parts of a computer you can touch'],
                ['Software', 'Programs and instructions that tell the computer what to do'],
                ['CPU', 'Central Processing Unit: the "brain" that carries out instructions'],
                ['RAM', 'Temporary memory used while the computer is on; cleared when it turns off'],
                ['ROM', 'Permanent memory that keeps start-up instructions'],
                ['Operating system', 'Software that manages the computer, e.g. Windows, Android'],
                ['Input device', 'Sends data into the computer, e.g. keyboard, mouse, microphone'],
                ['Output device', 'Shows results from the computer, e.g. monitor, printer, speakers'],
                ['Storage device', 'Keeps data long term, e.g. hard drive, SSD, USB flash drive'],
                ['Bit', 'The smallest unit of data: 0 or 1'],
                ['Byte', '8 bits'],
                ['Kilobyte (KB)', '1,024 bytes'],
                ['Megabyte (MB)', '1,024 kilobytes'],
                ['Gigabyte (GB)', '1,024 megabytes'],
                ['Binary', 'Number system that uses only 0 and 1'],
                ['Internet', 'A global network of connected computers'],
                ['World Wide Web', 'Web pages and sites you access through the internet'],
                ['Browser', 'Program used to view websites, e.g. Chrome'],
                ['URL', 'The address of a web page'],
                ['Email', 'Electronic mail sent over the internet'],
                ['Virus', 'Harmful program that copies itself and damages files'],
                ['Phishing', 'Fake messages that try to trick you into giving passwords or money'],
                ['Strong password', 'Long, with letters, numbers and symbols; never shared'],
                ['Backup', 'A copy of files kept safe in case the original is lost'],
                ['Spreadsheet', 'Program for working with numbers in rows and columns, e.g. Excel'],
            ]],

            ['official_team', 'Business Studies Basics',
                'Key business terms: from profit and loss to supply and demand.',
                ['Business'], [
                ['Business', 'An organisation that provides goods or services, usually to make a profit'],
                ['Goods', 'Physical products you can touch, e.g. clothes, food'],
                ['Services', 'Things done for people, e.g. teaching, transport'],
                ['Revenue', 'Money a business receives from sales'],
                ['Cost', 'Money a business spends to operate'],
                ['Profit', 'Revenue − costs (when revenue is bigger)'],
                ['Loss', 'When costs are bigger than revenue'],
                ['Entrepreneur', 'A person who starts a business and takes the risk'],
                ['Sole trader', 'A business owned and run by one person'],
                ['Partnership', 'A business owned by two or more people who share profits'],
                ['Capital', 'Money used to start or grow a business'],
                ['Demand', 'The amount of a product customers want to buy at a price'],
                ['Supply', 'The amount of a product businesses are willing to sell at a price'],
                ['Market', 'Where buyers and sellers meet to trade'],
                ['Marketing', 'Finding out what customers want and promoting products to them'],
                ['The 4 Ps of marketing', 'Product, Price, Place and Promotion'],
                ['Budget', 'A plan for future income and spending'],
                ['Asset', 'Something a business owns that has value'],
                ['Liability', 'Money a business owes'],
                ['Inflation', 'A general rise in prices over time'],
            ]],

            ['official_team', 'Smart Study Techniques',
                'Proven ways to learn faster and remember more. Use these with every set!',
                ['Study Tips', 'Exam Tips'], [
                ['Active recall', 'Testing yourself instead of re-reading; forces your brain to remember'],
                ['Spaced repetition', 'Reviewing material over increasing gaps (1 day, 3 days, 1 week)'],
                ['Pomodoro technique', 'Study for 25 minutes, then take a 5 minute break'],
                ['Interleaving', 'Mixing different topics in one session instead of one at a time'],
                ['Feynman technique', 'Explain a topic in simple words as if teaching a child'],
                ['Mind map', 'A diagram with the main idea in the middle and related ideas branching out'],
                ['Past papers', 'Practising real exam questions to learn the style and timing'],
                ['Sleep and memory', 'Sleep helps your brain store what you learned during the day'],
                ['Study environment', 'A quiet place with your phone away helps you focus'],
                ['Set small goals', 'Break big topics into small tasks you can finish today'],
                ['Teach a friend', 'Explaining to someone else shows what you really understand'],
                ['Review mistakes', 'Wrong answers show exactly what to study next'],
                ['Stay hydrated', 'Drinking water helps you stay alert and focused'],
                ['Exam day tip', 'Read every question carefully and answer the ones you know first'],
                ['Consistency', 'A little every day beats a lot the night before'],
            ]],
        ];
    }
}
