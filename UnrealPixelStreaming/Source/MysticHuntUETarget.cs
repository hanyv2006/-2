using UnrealBuildTool;
using System.Collections.Generic;
public class MysticHuntUETarget : TargetRules
{
    public MysticHuntUETarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Game;
        DefaultBuildSettings = BuildSettingsVersion.V5;
        ExtraModuleNames.Add("MysticHuntUE");
    }
}
