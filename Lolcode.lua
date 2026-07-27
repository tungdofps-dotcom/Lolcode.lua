 local success, result = pcall(function()
    return game:HttpGet("https://raw.githubusercontent.com/tungdofps-dotcom/Lolcode.lua/refs/heads/main/Lolcode.lua")
end)

if success and result then
    loadstring(result)()
else
    warn("Không tải được code gốc từ GitHub!")
end
