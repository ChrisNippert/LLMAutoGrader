using Pkg
Pkg.activate(".")
Pkg.add(["DotEnv", "HTTP", "JSON3"])

using HTTP, JSON3, DotEnv

DotEnv.load!()
api_key = ENV["OPENAI_API_KEY"]

assignment = read(ARGS[1], String)
rubric_information = read(ARGS[2], String)
sample_response = read(ARGS[3], String)

# Function to check if a file should be excluded
function should_exclude_file(filepath)
    filename = lowercase(basename(filepath))
    # Exclude .yml and .yaml files because these files in gradescope submissions contain PII
    return endswith(filename, ".yml") || endswith(filename, ".yaml")
end

# Function to get all files from a path (file or directory)
function get_all_files(path)
    files = []
    if isfile(path)
        if !should_exclude_file(path)
            push!(files, path)
        end
    elseif isdir(path)
        for (root, dirs, filenames) in walkdir(path)
            for filename in filenames
                filepath = joinpath(root, filename)
                if !should_exclude_file(filepath)
                    push!(files, filepath)
                end
            end
        end
    end
    return files
end

# Collect all files from all arguments (files and folders)
all_files = []
for arg in ARGS[4:end]
    append!(all_files, get_all_files(arg))
end

student_files = collect(((filepath, read(filepath, String)) for filepath in all_files))


system_prompt = """
You are a model designed to assist in grading assignments by students.
You are given the assignment, rubric information, and then the student's output files.
Respond with a score broke down how the information provided tells you to as well as an AI score (0,1) of how likely you think the response was AI assisted, and be pretty succinct.

Here is the assignment:
$(assignment)

Here is the rubric and other supplementary information:
$(rubric_information)

Here are the students files:
$(student_files)

A sample response is as follows:
$(sample_response)
"""

println("Grading student files: $all_files")

headers = [
    "Content-Type" => "application/json",
    "Authorization" => "Bearer $api_key"
]

body = JSON3.write(Dict(
    "model" => "gpt-5-mini",
    "input" => "$system_prompt"
))

resp = HTTP.post("https://api.openai.com/v1/responses", headers, body)

response_data = JSON3.read(String(resp.body))
message_content = response_data.output[2].content[1].text
println(message_content)
