return function()
  local NavigationCore = require(script.Parent.Parent.src.Core.NavigationCore)

  local function stub(methods)
    local result = {}
    for _, name in ipairs(methods) do
      local methodName = name
      result[methodName] = function() end
    end
    return result
  end

  local function createCore(config)
    local modules = {
      CharacterManager = stub({
        "GetCharacter",
        "GetHumanoid",
        "GetRoot",
        "IsAlive",
        "IsAnchored",
        "Destroy",
      }),
      PathfindingEngine = stub({
        "SetOnResult",
        "GetOnResult",
        "SetOnBlocked",
        "SetOnUnblocked",
        "RequestPath",
        "Cancel",
        "GetLatest",
        "Destroy",
      }),
      MovementController = stub({
        "SetOnStatus",
        "GetStatus",
        "Start",
        "Stop",
        "Destroy",
      }),
    }

    return NavigationCore.new({
      config = config,
      modules = modules,
    }), modules
  end

  local function baseConfig(overrides)
    local config = {
      enabled = true,
      pathfindingEnabled = false,
      movementEnabled = true,
      adaptiveRepathEnabled = false,
      multiThreatAnalysisEnabled = false,
      evidenceLedgerEnabled = false,
      telemetryPanelEnabled = false,
    }

    for key, value in pairs(overrides or {}) do
      config[key] = value
    end

    return config
  end

  describe("NavigationCore capabilities", function()
    it("does not expose local movement when pathfinding is disabled", function()
      local core = createCore(baseConfig())
      local capabilities = core:GetCapabilities()

      expect(capabilities.LocalMovement.available).to.equal(true)
      expect(capabilities.LocalMovement.enabled).to.equal(false)
      expect(capabilities.LocalMovement.usable).to.equal(false)

      core:Destroy()
    end)

    it("exposes local movement only when all three gates are enabled", function()
      local core = createCore(baseConfig({
        pathfindingEnabled = true,
      }))
      local capabilities = core:GetCapabilities()

      expect(capabilities.LocalMovement.available).to.equal(true)
      expect(capabilities.LocalMovement.enabled).to.equal(true)
      expect(capabilities.LocalMovement.usable).to.equal(true)

      core:Destroy()
    end)

    it("returns defensive capability snapshots", function()
      local core = createCore(baseConfig({
        pathfindingEnabled = true,
      }))
      local capabilities = core:GetCapabilities()
      capabilities.LocalMovement.usable = false

      local latest = core:GetCapabilities()
      expect(latest.LocalMovement.usable).to.equal(true)

      core:Destroy()
    end)

    it("does not destroy injected modules", function()
      local destroyed = 0
      local core, modules = createCore(baseConfig())
      modules.CharacterManager.Destroy = function()
        destroyed += 1
      end

      core:Destroy()
      expect(destroyed).to.equal(0)
    end)
  end)
end
