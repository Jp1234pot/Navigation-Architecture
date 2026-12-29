return function()
  local Config = require(script.Parent.Parent.src.Foundations.A.Config)

  describe("Config", function()
    it("freezes the validated configuration and nested path costs", function()
      local config = Config.Create()
      expect(table.isfrozen(config)).to.equal(true)
      expect(table.isfrozen(config.pathCosts)).to.equal(true)
    end)

    it("returns independent mutable defaults", function()
      local defaults = Config.GetDefaults()
      expect(table.isfrozen(defaults)).to.equal(false)
      expect(table.isfrozen(defaults.pathCosts)).to.equal(false)
    end)
  end)
end
