> **Design archive** · This record describes the earlier design or compact alpha. Use the [iPeel beta handoff](HANDOFF.md) for current behavior.

# Partner photo albums

[Open the phone](https://lml-studio.github.io/iPeel/phone/) and use **Settings → Partner texts → Preview album**. Each of the 16 fictional adult partners has 12 vertical illustrations. Previewing a photo never changes the next match result. [See the score rules](PHONE.md#end-a-match).

![Selene's four photo ranges](media/phone/album.jpg)

## Files and framing

The [original portrait sheet](../storyboard/art/romance.png) identifies the sender. The [album art](../storyboard/art/partners) uses the lowercase sender name and a two-digit scene index. For instance, [Selene's mirror photo](../storyboard/art/partners/selene-07.webp) is scene 07. Keep the indices stable so older messages open the same attachments.

| Index | Match K.O.s | Scenes in order |
| --- | --- | --- |
| 00 to 02 | 0 | Heart in two, All packed, Last petal |
| 03 to 05 | 1 to 4 | Cold coffee, Back to practice, Still waiting |
| 06 to 08 | 5 to 9 | Baked for you, Date night, Heart at sunset |
| 09 to 11 | 10 or more | Feet up, Fireworks, Table for two |

OpenAI ImageGen produced 32 sheets using the portrait reference. Each sheet contains six scenes. After checking the seams, we exported 192 individual WebP photos at quality 86. Each file is 408 by 612 or 412 by 618 pixels. The phone fits the entire picture into a 400 by 600 frame before scaling the handset. Together the files use about 14.3 MB. Only the offline phone embeds the full set. The web version fetches individual images as needed.

The [album viewer](../storyboard/phone/album.js) resolves a saved scene index against a fixed list of images. Browser history stores no image bytes. A message created before albums keeps the original portrait. The [album test](../tests/partner-albums.cjs) checks every photo in both builds. The installed Forever alpha does not include these browser assets.

## Illustration prompts

The shared production brief below combines the reference coordinates, a character description and one of the two scene lists. Individual corrections emphasized mature facial proportions, natural hands, cloven hooves for Tauren, two toes for trolls and clean edges between scenes. These are prompt templates. Individual drawings vary in pose and detail.

Create a production-ready SQUARE sprite sheet of SIX distinct vertical fantasy illustrations. Exactly THREE equal columns horizontally and TWO equal rows vertically. Each panel is a 2:3 vertical photograph, no gutters, no borders, no text or captions, no logos, full bleed to the edges. Seams exactly at x=33.33%, x=66.66%, y=50%. Keep each subject centered with 7% safe margins. Use the uploaded 4 by 4 picture ONLY as the identity reference. Disregard its layout. Use ONLY the ONE adult character shown in row {row}, column {column} (counting from the top left) in all six cells. {character} Keep exact face, species, skin, hairstyle and identifying jewelry in all 6 images. One person only in each cell. Rich hand-painted contemporary fantasy RPG comic art like reference, luminous rim light, confident edges, expressive, genuinely spontaneous candid smartphone snapshots sent to a sweetheart. Distinct backgrounds, lighting, compositions, gestures, camera angles and outfits per tile. Fully clothed mature adult, wholesome playful romantic tone. Avoid duplicate poses, extra fingers or limbs, floating UI, writing, logos, numbers. Use these six shots IN ORDER.

### First sheet, scenes 00 to 05

- Top left. Tragicomic breakup selfie, melodramatic frown and two halves of a torn red paper heart, rainy window.
- Top middle. Mock outrage at the camera, clutching a half-packed little suitcase, standing by front door, framed knees-up.
- Top right. Dramatic sad pout under a soft blanket holding a single drooping flower in cool light.
- Lower left. Unimpressed raised eyebrow over a steaming mug at kitchen counter in morning light.
- Lower middle. Eyes rolling while sitting on a fence beside straw practice dummy, arms crossed, woods, late afternoon.
- Lower right. Comically bored expression resting cheek on hand at an inn table with a pie cooling, warm light. Reserved, no romance celebration in these six.

### Second sheet, scenes 06 to 11

- Top left. Proud tender smile offering homemade heart-shaped pastry toward camera from a flour-dusted kitchen counter, morning light.
- Top middle. Full-length mirror phone selfie at home showing the new elegant evening outfit getting ready for a date, visible mirror rim and whole figure from head to boots, happy confident smile, phone held away from face.
- Top right. Glowing cheeks making a heart shape with hands on a flower-covered bridge in sunset light.
- Lower left. Playful romantic foot photo at home, seated comfortably on sofa in casual trousers, both bare feet (cloven hooves for Tauren) side by side visible large in lower foreground, recognizable smiling face and exaggerated wink behind them, heart cushion and cozy fairy lights.
- Lower middle. Exuberant celebration under fireworks leaning towards lens blowing a big kiss with sparkling hearts, dramatic night sky.
- Lower right. Leaned close to camera flushed and lovestruck with red roses and candlelight ready for dinner for two, dreamy strong eye contact. All six are distinct romantic snapshots of the same fully clothed grown-up.

### Character reference positions

Rows and columns start at one. The references follow the portrait sheet from left to right.

- **1, 1**. Alden, male human in his thirties, warm deep brown skin, short tousled black curls, stubble, thick black brows, cobalt scarf, silver and gold accents, blue phone. Home in a stone castle with wild blue roses.
- **1, 2**. Mira, woman human in her thirties, freckled green eyes, gold hoops, copper-red side braid, forest green outfit, rose phone. Cozy cottage above a river.
- **1, 3**. Bram, older male dwarf, stocky strong adult, ruddy cheeks, bushy brows, immense honey blond braided beard with gold clasps, golden phone, fur collar, alpine forge.
- **1, 4**. Hildi, mature woman dwarf, large twin thick red plaits, freckled, gold nose ring and square earrings, red phone, white fur trim. Snowy mountain inn.
- **2, 1**. Thalen, male night elf, mature and athletic, lavender skin white cheek markings, flowing green hair, long elf ears, white short goatee, emerald phone, moon-temple home.
- **2, 2**. Selene, woman night elf, adult purple skin, white scrolling forehead and cheek marks, flowing cobalt hair, golden leaf earrings, very long pointed ears, purple phone. Moonlit lilac forest house.
- **2, 3**. Dex, senior gnome man, elderly short inventor, thick white moustache and white wispy hair, bronze goggles over brows, big nose, gold phone, workshop with tiny gears.
- **2, 4**. Tilly, adult gnome woman in her thirties, mature adult features and proportions, freckles, pink twin buns, brass goggles, golden scarf, pink phone. Clockwork town.
- **3, 1**. Drog, adult muscular orc man with moss green skin, gold hoops, black swept hair and short beard, two lower tusks, fur collar and red phone. A desert stronghold.
- **3, 2**. Kora, adult woman orc with olive green skin, chunky magenta braid, red cheek paint, gold hoops and small lower tusks, pink phone, desert warrior lodge.
- **3, 3**. Silas, mature male spectral undead, ashen lilac skin, swept white hair, glowing amber eyes in dark sockets, black elegant coat, purple phone. Candlelit Gothic estate.
- **3, 4**. Vera, adult woman spectral undead, ashen lilac skin, upswept purple hair and gold drop earrings, glowing amber eyes, dark violet and gold gown, black phone. Romantic gothic candlelit attic.
- **4, 1**. Hanu, adult masculine anthropomorphic bull, broad bovine muzzle, brown fur and mane, gold septum ring, cream curved horns, hooves, blue phone. Cozy prairie lodge.
- **4, 2**. Muna, adult feminine anthropomorphic cow, tan cream fur, pale blond braids, horns and muzzle, gold hoops and hooves, pink phone. Sunlit lodge on a bluff.
- **4, 3**. Zalo, adult male troll, sky-blue skin, very long pointed ears and nose, huge curved tusks, gold rings, white face markings, red mohawk, turquoise phone, palm beach home.
- **4, 4**. Zina, adult female troll, blue skin, swept bright orange hair with gold beads, white forehead and cheek markings, long pointed ears, small tusks, orange phone. Tropical island villa.
