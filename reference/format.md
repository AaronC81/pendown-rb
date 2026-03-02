# File Format

All multi-byte values are little-endian.
## Header

### Signature
Documents begin with: `50 44 04 07`

Then:
- uint32 for page width in **typographical points** (1/72in, 0.3528mm) **x 1000**. e.g. a 200mm document is 564975
- uint32 for page height in the same format
- 16 zeroes before fonts begin
### Fonts
1C is number of fonts, which then follow immediately - each is:
- Some kind of unique-to-this-document font ID (uint8)
- A font name terminated by 0D
- uint32 for the size (width) of the font **x16** (e.g. size 8 is 128)
- uint32 for the height of the font **x16**
### Horizontal Rulers
Immediately after fonts, all of my documents contain a uint32 for the number of horizontal rulers (default 1). The rulers follow immediately.

Each ruler has:
- uint32 for a document-unique ruler ID
- uint32 for left margin ruler, in the same "point x1000" format as the document size
- uint32 for right margin ruler
- **by default**, there are 64 bytes of 00s. If you add additional marks to the ruler by clicking on it, they appear as uint32s in this space instead. This means you can only add 16 marks to the ruler; the UI will do nothing if you try to add a 17th. (These marks are used as tab-stops.)

### Vertical Rulers
Vertical rulers are specified at the **END** of the document, immediately after the last paragraph, but i'm putting this here for proximity to horizontal rulers.

Starts with uint32 of the number of vertical rulers. Each page automatically has its own vertical ruler.

Each vertical ruler then seems to be 52 bytes. 
Seems to be:
- 4 bytes of 0
- Some kind of uint32 identifier
- uint32 for top in the "point x1000" format (default `74 DD 00 00`)
- uint32 for end (default `2C FD 0B 00`)
- 32 bytes of padding, in which up to 8 markers can be added, like a horizontal ruler. These seem to implement some kind of paragraph snapping, but I'm not entirely sure how this works.
- Another 4 bytes of 0


## Content

### Paragraph Count

Immediately after the horizontal rulers, there is a uint32 of the number of paragraphs. The first paragraph follows immediately afterwards, and following ones appear in sequence. (No delimiter.)

### Paragraphs

A paragraph is a sequence of text entered without pressing Return. Pressing Return creates a new paragraph.

The content of a paragraph can wrap onto multiple lines (or even multiple pages) if it runs out of width. This is done automatically in PenDown, but delimited by a `\r` in the file format.

A paragraph of content length zero is a blank line.
Alternatively, extra blank lines can be encoded by prepending a paragraph's content with `\n` repeatedly.

Paragraph starts with uint32 for the length of the **content** (not the entire data block). This length includes any formatting characters.

Then this follows:
```
LL LL LL LL PP PP PP PP HH HH HH HH RR RR RR RR II KK CC CC JJ 00 00 00
```
Where:
- `L` is the number of lines occupied by this paragraph. This includes automatic wrapping and any leading `\n` characters. (Assuming uint32, only seen one byte.)
- `P` is the amount of line spacing on this line, as configured with the "Leading" tool. Unsure of the units here, but when interpreted as a uint32, it's 1000 x the "steps" in the UI. (e.g. if your step is 1 and you click the button 5 times, the value is 5000.) Line spacing also affects wrapping within the same paragraph.
- `H` is the **height** of the font for this paragraph, x1000. (e.g. height 8 font would be 8000). This is unaffected by size, and whether the paragraph spans multiple lines. The font referenced by ID also specifies this - albeit in a different unit - so I'm not sure why it's repeated here.
- `R` is the ruler ID which affects the position of this line
- `I` is the font ID.
- `K` is colour (0-15, black is 7)
- `C` appears to be the page number of the first non-whitespace character, starting from 1. (This might be included for finding the correct vertical rulers...?)
- `J` is justification - 0 = left, 1 = left+right, 2 = right, 4 = centre

After this, the content (of length specified before).

The next paragraph follows immediately afterwards.

### Formatting
Underline start: `19 C0 10`
Underline stop: `19 00 00`
Superscript start: `0B A0 0F 00`
Subscript start: `0B 60 F0 FF`
Script stop: `0B A0 0F 00`

Inline ("marked block") colour does not work correctly on my copy of PenDown, it either does nothing or highlights the entire line.

Whole-line underline is not implemented any differently despite being a separate UI option.