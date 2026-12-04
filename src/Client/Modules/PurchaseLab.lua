--!strict
-- This is a local test adapter. It intentionally never calls MarketplaceService.
local PurchaseLab = {}
PurchaseLab.__index = PurchaseLab

local ALLOWED_TYPES = {
	GamePass = true,
	DeveloperProduct = true,
	Asset = true,
	Bundle = true,
	Subscription = true,
}

function PurchaseLab.new()
	local self = setmetatable({
		_event = Instance.new("BindableEvent"),
		_sequence = 0,
	}, PurchaseLab)
	self.Simulated = self._event.Event
	return self
end

function PurchaseLab:Simulate(productId, productType, displayName)
	local id = tonumber(productId)
	if not id or id < 1 or id % 1 ~= 0 then
		return false, "Enter a positive numeric catalog ID."
	end
	if not ALLOWED_TYPES[productType] then
		return false, "Choose a supported test item type."
	end

	self._sequence += 1
	local result = {
		Id = self._sequence,
		ProductId = id,
		ProductType = productType,
		DisplayName = tostring(displayName or ("Test item " .. tostring(id))),
		Status = "SIMULATED",
		CreatedAt = os.date("!%Y-%m-%dT%H:%M:%SZ"),
		Notice = "Local test event only. No purchase, Marketplace prompt, or entitlement was created.",
	}
	self._event:Fire(result)
	return true, result
end

function PurchaseLab:Destroy()
	self._event:Destroy()
end

return PurchaseLab