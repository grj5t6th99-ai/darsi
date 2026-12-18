# Darsi: lesson pack builder for teachers

Upload a lesson (PDF, Word, PowerPoint, text or a photo of a textbook page) and get:

1. **Lesson plan**: objectives, success criteria, key vocabulary, a timed lesson sequence, differentiation, assessment and homework
2. **Worksheets**: Support, Core and Challenge levels, with answer keys
3. **PowerPoint**: 9 to 12 slides with teacher notes
4. **Qatar identity activities**: classroom activities linking the lesson to Arabic language, Islamic values, Qatari heritage, citizenship and Qatar National Vision 2030, plus a worksheet

Teachers can ask for changes in plain words, download Word (.docx) and PowerPoint (.pptx) files, and save packs to a private library.

## Status

- **Live, working version:** runs inside Claude (claude.ai), which provides the AI generation, file downloads and the saved library.
- **This repository / GitHub Pages:** the page opens and shows the sample pack (Grade 5 Science: The water cycle), but **Generate, downloads and the library do not work here yet**. They need a small server that connects to the Anthropic API; that is the planned next step.

## Files

- `index.html`: the whole app in one file (HTML, CSS and JavaScript). Libraries (JSZip, PptxGenJS, PDF.js) load from cdnjs when needed.
