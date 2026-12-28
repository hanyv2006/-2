using UnrealBuildTool;
public class MysticHuntUE : ModuleRules
{
    public MysticHuntUE(ReadOnlyTargetRules Target) : base(Target)
    {
        PCHUsage = PCHUsageMode.UseExplicitOrSharedPCHs;
        PublicDependencyModuleNames.AddRange(new string[] { "Core", "CoreUObject", "Engine", "InputCore", "EnhancedInput", "UMG", "Niagara" });
        PrivateDependencyModuleNames.AddRange(new string[] { });
    }
}
