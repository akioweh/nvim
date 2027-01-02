local dir = vim.fn.stdpath("data") .. "/lt-utils"

---@type vim.lsp.Config
return {
  init_options = {
    ltex = { externalFiles = { managedByEditor = false } },
  },
  settings = {
    cmd_env = {
      JAVA_OPTS = "-Xms32m -Xmx2g -XX:+UseZGC -XX:+ZGenerational -XX:ZUncommitDelay=30",
    },
    ltex = {
      languageToolHttpServerUri = "http://localhost:8081/",

      dictionary = { ["en-US"] = { ":" .. dir .. "/ltex.dictionary.en-US.txt" } },
      disabledRules = { ["en-US"] = { ":" .. dir .. "/ltex.disabledRules.en-US.txt" } },
      hiddenFalsePositives = { ["en-US"] = { ":" .. dir .. "/ltex.hiddenFalsePositives.en-US.txt" } },
    },
  },
}
