@isTest
private class ZUKE_HookRegistryTest
{
	static Boolean beforeFeatureRan = false;
	static Boolean afterFeatureRan = false;
	static Boolean beforeScenarioRan = false;
	static Boolean afterScenarioRan = false;

	private class TestBeforeFeatureHook implements ZUKE_HookRegistry.BeforeFeatureHook
	{
		public void beforeFeature(ZUKE_Feature feature)
		{
			beforeFeatureRan = true;
		}
	}

	private class TestAfterFeatureHook implements ZUKE_HookRegistry.AfterFeatureHook
	{
		public void afterFeature(ZUKE_Feature feature)
		{
			afterFeatureRan = true;
		}
	}

	private class TestBeforeScenarioHook implements ZUKE_HookRegistry.BeforeScenarioHook
	{
		public void beforeScenario(ZUKE_Scenario scenario)
		{
			beforeScenarioRan = true;
		}
	}

	private class TestAfterScenarioHook implements ZUKE_HookRegistry.AfterScenarioHook
	{
		public void afterScenario(ZUKE_Scenario scenario)
		{
			afterScenarioRan = true;
		}
	}

	@isTest
	static void testRegisterAndRunBeforeFeature()
	{
		ZUKE_HookRegistry.clearAll();
		ZUKE_HookRegistry.registerBeforeFeature(new TestBeforeFeatureHook());

		ZUKE_Feature feature = new ZUKE_Feature('TestFeature', new List<ZUKE_Scenario>());
		ZUKE_HookRegistry.runBeforeFeature(feature);

		System.assert(beforeFeatureRan, 'Before feature hook should have run');
	}

	@isTest
	static void testRegisterAndRunAfterFeature()
	{
		ZUKE_HookRegistry.clearAll();
		ZUKE_HookRegistry.registerAfterFeature(new TestAfterFeatureHook());

		ZUKE_Feature feature = new ZUKE_Feature('TestFeature', new List<ZUKE_Scenario>());
		ZUKE_HookRegistry.runAfterFeature(feature);

		System.assert(afterFeatureRan, 'After feature hook should have run');
	}

	@isTest
	static void testClearAll()
	{
		ZUKE_HookRegistry.clearAll();
		ZUKE_HookRegistry.registerBeforeFeature(new TestBeforeFeatureHook());
		ZUKE_HookRegistry.clearAll();

		beforeFeatureRan = false;
		ZUKE_Feature feature = new ZUKE_Feature('TestFeature', new List<ZUKE_Scenario>());
		ZUKE_HookRegistry.runBeforeFeature(feature);

		System.assert(!beforeFeatureRan, 'No hooks should run after clearAll');
	}
}
