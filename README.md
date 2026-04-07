# llmAutoGrader

A tiny Julia CLI that grades student submissions with the OpenAI Responses API.

It takes:
- assignment text
- rubric text
- sample response text
- one or more student files or folders

Then it sends everything to the model and prints a concise grading result.

## Quick Start

1. Install Julia.
2. Set your API key in a `.env` file at the project root:

```env
OPENAI_API_KEY=your_key_here
```

3. Run:

```bash
julia main.jl <assignment_file> <rubric_file> <sample_response_file> <student_file_or_folder> [more student files/folders...]
```

## Example

Using the sample data in this repo:

```bash
julia main.jl data/2P.txt data/rubric.txt data/sample_response.txt data/student
```

Or pass specific files:

```bash
julia main.jl data/2P.txt data/rubric.txt data/sample_response.txt data/student/Analysis.txt data/student/MapTest.java
```

## Notes

- You can mix files and directories for student input.
- `.yml` and `.yaml` files are automatically ignored.
- The script currently calls `Pkg.add` at startup, so first run may take longer.
- Output is printed to stdout.
- Could easily be translated to use local LLMs for data confidentiality
- Omni-modal models may work with some tweaking allowing grading of images of documents

## Output Shape

The model is prompted to return:
- score breakdown based on rubric
- brief explanation
- AI-assist likelihood score from 0 to 1 (Take with a grain of salt since it's post-hoc inference)
