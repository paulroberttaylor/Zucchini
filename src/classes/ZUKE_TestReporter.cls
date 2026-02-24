/**
 *  Provides structured test result reporting for Zucchini BDD tests.
 *  Formats test results in a clear, readable format in debug logs.
 *
 *  Usage:
 *    ZUKE_TestReporter reporter = new ZUKE_TestReporter();
 *    ZUKE_HookRegistry.registerBeforeFeature(reporter);
 *    ZUKE_HookRegistry.registerAfterFeature(reporter);
 *    ZUKE_HookRegistry.registerBeforeScenario(reporter);
 *    ZUKE_HookRegistry.registerAfterScenario(reporter);
 **/
public class ZUKE_TestReporter implements
	ZUKE_HookRegistry.BeforeFeatureHook,
	ZUKE_HookRegistry.AfterFeatureHook,
	ZUKE_HookRegistry.BeforeScenarioHook,
	ZUKE_HookRegistry.AfterScenarioHook
{
	private Integer scenarioCount = 0;
	private Integer scenarioPassCount = 0;
	private Long featureStartTime;
	private Long scenarioStartTime;

	public void beforeFeature(ZUKE_Feature feature)
	{
		scenarioCount = 0;
		scenarioPassCount = 0;
		featureStartTime = System.currentTimeMillis();

		System.debug(LoggingLevel.INFO, '');
		System.debug(LoggingLevel.INFO, '========================================');
		System.debug(LoggingLevel.INFO, 'FEATURE: ' + feature.getName());
		if (!feature.getTags().isEmpty())
		{
			System.debug(LoggingLevel.INFO, '  Tags: ' + String.join(feature.getTags(), ' '));
		}
		System.debug(LoggingLevel.INFO, '========================================');
	}

	public void afterFeature(ZUKE_Feature feature)
	{
		Long elapsed = System.currentTimeMillis() - featureStartTime;
		System.debug(LoggingLevel.INFO, '');
		System.debug(LoggingLevel.INFO, '----------------------------------------');
		System.debug(LoggingLevel.INFO, 'FEATURE SUMMARY: ' + feature.getName());
		System.debug(LoggingLevel.INFO, '  Scenarios: ' + scenarioPassCount + ' passed, '
			+ (scenarioCount - scenarioPassCount) + ' failed, ' + scenarioCount + ' total');
		System.debug(LoggingLevel.INFO, '  Duration: ' + elapsed + 'ms');
		System.debug(LoggingLevel.INFO, '========================================');
	}

	public void beforeScenario(ZUKE_Scenario scenario)
	{
		scenarioCount++;
		scenarioStartTime = System.currentTimeMillis();

		System.debug(LoggingLevel.INFO, '');
		System.debug(LoggingLevel.INFO, '  SCENARIO: ' + scenario.getName());
		if (!scenario.getTags().isEmpty())
		{
			System.debug(LoggingLevel.INFO, '    Tags: ' + String.join(scenario.getTags(), ' '));
		}
	}

	public void afterScenario(ZUKE_Scenario scenario)
	{
		Long elapsed = System.currentTimeMillis() - scenarioStartTime;
		scenarioPassCount++;
		System.debug(LoggingLevel.INFO, '    PASSED (' + elapsed + 'ms)');
	}

	public static String formatFailureReport(ZUKE_FeatureTestFailuresException ex)
	{
		String report = '\n====== ZUCCHINI TEST FAILURE REPORT ======\n';
		report += 'Total failures: ' + ex.getTestFailureExceptionList().size() + '\n\n';

		Integer failNum = 0;
		for (ZUKE_FeatureTestFailureException failure : ex.getTestFailureExceptionList())
		{
			failNum++;
			report += '--- Failure ' + failNum + ' ---\n';
			report += failure.getMessage() + '\n\n';
		}

		report += '==========================================\n';
		return report;
	}

	public static String formatUnmatchedStepsReport(ZUKE_UnmatchableStepsException ex)
	{
		String report = '\n====== UNMATCHED STEPS REPORT ======\n';
		report += ex.getMessage() + '\n\n';
		report += 'To resolve, create Step classes for each unmatched step.\n';
		report += 'You can auto-generate templates by executing the commands below in Anonymous Apex:\n\n';

		for (ZUKE_UnmatchableStepException stepEx : ex.getUnmatchedStepExceptionList())
		{
			report += '  ' + stepEx.getMessage() + '\n';
		}

		report += '\n====================================\n';
		return report;
	}
}
