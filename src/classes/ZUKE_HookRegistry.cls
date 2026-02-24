public class ZUKE_HookRegistry
{
	public interface BeforeFeatureHook
	{
		void beforeFeature(ZUKE_Feature feature);
	}

	public interface AfterFeatureHook
	{
		void afterFeature(ZUKE_Feature feature);
	}

	public interface BeforeScenarioHook
	{
		void beforeScenario(ZUKE_Scenario scenario);
	}

	public interface AfterScenarioHook
	{
		void afterScenario(ZUKE_Scenario scenario);
	}

	private static List<BeforeFeatureHook> beforeFeatureHooks = new List<BeforeFeatureHook>();
	private static List<AfterFeatureHook> afterFeatureHooks = new List<AfterFeatureHook>();
	private static List<BeforeScenarioHook> beforeScenarioHooks = new List<BeforeScenarioHook>();
	private static List<AfterScenarioHook> afterScenarioHooks = new List<AfterScenarioHook>();

	public static void registerBeforeFeature(BeforeFeatureHook hook)
	{
		beforeFeatureHooks.add(hook);
	}

	public static void registerAfterFeature(AfterFeatureHook hook)
	{
		afterFeatureHooks.add(hook);
	}

	public static void registerBeforeScenario(BeforeScenarioHook hook)
	{
		beforeScenarioHooks.add(hook);
	}

	public static void registerAfterScenario(AfterScenarioHook hook)
	{
		afterScenarioHooks.add(hook);
	}

	public static void runBeforeFeature(ZUKE_Feature feature)
	{
		for (BeforeFeatureHook hook : beforeFeatureHooks)
		{
			hook.beforeFeature(feature);
		}
	}

	public static void runAfterFeature(ZUKE_Feature feature)
	{
		for (AfterFeatureHook hook : afterFeatureHooks)
		{
			hook.afterFeature(feature);
		}
	}

	public static void runBeforeScenario(ZUKE_Scenario scenario)
	{
		for (BeforeScenarioHook hook : beforeScenarioHooks)
		{
			hook.beforeScenario(scenario);
		}
	}

	public static void runAfterScenario(ZUKE_Scenario scenario)
	{
		for (AfterScenarioHook hook : afterScenarioHooks)
		{
			hook.afterScenario(scenario);
		}
	}

	public static void clearAll()
	{
		beforeFeatureHooks.clear();
		afterFeatureHooks.clear();
		beforeScenarioHooks.clear();
		afterScenarioHooks.clear();
	}
}
