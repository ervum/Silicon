--!strict

---> Lazy-loading dependency locator scoped to the plugin's root Script.
---> Calling self.<ScriptName> requires the matching descendant ModuleScript and caches the result.
---> Calling self.__<ScriptName>__ returns the ModuleScript instance itself without requiring it.

local Root = script:FindFirstAncestorOfClass('Script');

if not Root then
	error(`[Silicon GetDependencies] No ancestor Script found above '{script:GetFullName()}'.`);
end

local DynamicRequire: any = require;
local ModuleMap: { [string]: ModuleScript } = { };



for _: number, Object in Root:GetDescendants() do
	if (Object ~= script) and Object:IsA('ModuleScript') then
		if ModuleMap[Object.Name] then
			warn(`[Silicon GetDependencies] Duplicate ModuleScript name '{Object.Name}' at '{Object:GetFullName()}'.`);
		else
			ModuleMap[Object.Name] = Object;
		end
	end
end



return setmetatable({ }, {
	__index = function(Table: { [string]: any }, Key: any): (any)
		if (typeof(Key) ~= 'string') then return nil end

		local ManuallyRequire: boolean = (#Key > 4) and (string.sub(Key, 1, 2) == '__') and (string.sub(Key, -2) == '__');
		local ModuleName: string = ManuallyRequire and string.sub(Key, 3, (#Key - 2)) or Key;
		local TargetModule = ModuleMap[ModuleName];

		if not TargetModule then return nil end

		local Requested: any = ManuallyRequire and TargetModule or DynamicRequire(TargetModule);

		rawset(Table, Key, Requested);

		return Requested;
	end,
});
