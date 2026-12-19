# Darsi: lesson pack builder for teachers

Upload a lesson (PDF, Word, PowerPoint, text or a photo of a textbook page) and get:

1. **Lesson plan**: objectives, success criteria, key vocabulary, a timed lesson sequence, differentiation, assessment and homework
2. **Worksheets**: Support, Core and Challenge levels, with answer keys
3. **PowerPoint**: 9 to 12 slides with teacher notes
4. **Qatar identity activities**: classroom activities linking the lesson to Arabic language, Islamic values, Qatari heritage, citizenship and Qatar National Vision 2030, plus a worksheet

Teachers can ask for changes in plain words, download Word (.docx) and PowerPoint (.pptx) files, and save packs to a private library.

## Status

- **Live, working version:** runs inside Claude (claude.ai), which provides the AI generation, file downloads and the saved library.
- **GitHub Pages:** works with an Anthropic API key. Paste it in the "AI connection" box on the left; it is saved only in that browser and sent only to Anthropic. Downloads work; the saved library is only in the Claude version. Never put an API key in this repository.

## Files

- `index.html`: the whole app in one file (HTML, CSS and JavaScript). Libraries (JSZip, PptxGenJS, PDF.js) load from cdnjs when needed.
