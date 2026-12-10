io.write("Enter filename (full path): ")
local file = read()
if not fs.exists(file) then
    print("File doesn't exist")
    return 1
end
local temp = io.open("temp", "w")
for line in io.lines(file) do
    temp:write(string.gsub(line,"\t","    ") .. "\n")
end
temp:close()
fs.delete(file)
fs.move("temp",file)
print("Done")