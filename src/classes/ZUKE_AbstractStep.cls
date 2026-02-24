/**
 *  Abstract base class for ZUKE_Step implementations.
 *  Reduces boilerplate by providing common functionality.
 *
 *  Subclasses only need to implement:
 *    - getTargetFeatureName()
 *    - getType()
 *    - getMatchableRegexList()
 *    - doInitialize(Matcher matcher)  -- extract values from regex groups
 *    - doTest(ZUKE_Scenario scenario) -- execute the actual test logic
 *
 *  Example usage:
 *    public class MyGivenStep extends ZUKE_AbstractStep {
 *        Integer count;
 *
 *        public String getTargetFeatureName() { return 'MyFeature'; }
 *        public ZUKE_StepTypeEnum getType() { return ZUKE_StepTypeEnum.GIVEN_STEP; }
 *        public List<String> getMatchableRegexList() {
 *            return new List<String>{ '^there are (\\d+) items$' };
 *        }
 *        protected void doInitialize(Matcher matcher) {
 *            count = Integer.valueOf(matcher.group(1));
 *        }
 *        protected Boolean doTest(ZUKE_Scenario scenario) {
 *            scenario.getScenarioValuesbyNameMap().put('count', count);
 *            return true;
 *        }
 *    }
 **/
public abstract class ZUKE_AbstractStep implements ZUKE_Step
{
	protected String stepAsString;

	public String getStepAsString() { return stepAsString; }

	public abstract String getTargetFeatureName();
	public abstract ZUKE_StepTypeEnum getType();
	public abstract List<String> getMatchableRegexList();

	/**
	 *  Override this method to extract dynamic values from regex matcher groups.
	 *  The matcher is already matched against one of the regexes from getMatchableRegexList().
	 **/
	protected abstract void doInitialize(Matcher matcher);

	/**
	 *  Override this method to implement the actual test logic.
	 *  Use scenario.getScenarioValuesbyNameMap() to share data between steps.
	 *  Use scenario.getDataTable(stepAsString) to access data tables.
	 *  Use scenario.getDocString(stepAsString) to access doc strings.
	 *
	 *  @return true if the test passes
	 **/
	protected abstract Boolean doTest(ZUKE_Scenario scenario);

	public void initialize(String stepAsString)
	{
		this.stepAsString = stepAsString;
		Matcher matcher = ZUKE_StepInitializeHelper.getMatcher(this, stepAsString);
		doInitialize(matcher);
	}

	public Boolean test(ZUKE_Scenario scenario)
	{
		return doTest(scenario);
	}

	// Convenience methods for subclasses

	/**
	 *  Get the shared scenario values map for cross-step communication.
	 **/
	protected Map<String, Object> getValues(ZUKE_Scenario scenario)
	{
		return scenario.getScenarioValuesbyNameMap();
	}

	/**
	 *  Get a value from the scenario values map, cast to the expected type.
	 **/
	protected Object getValue(ZUKE_Scenario scenario, String key)
	{
		return scenario.getScenarioValuesbyNameMap().get(key);
	}

	/**
	 *  Put a value into the scenario values map.
	 **/
	protected void putValue(ZUKE_Scenario scenario, String key, Object value)
	{
		scenario.getScenarioValuesbyNameMap().put(key, value);
	}

	/**
	 *  Assert that two values are equal. Throws ZUKE_AssertException on failure
	 *  (safe to use, unlike System.assertEquals which is fatal).
	 **/
	protected void assertEquals(Object expected, Object actual, String message)
	{
		if (expected != actual)
		{
			throw new ZUKE_AssertException(message + ' Expected: ' + expected + ', Actual: ' + actual);
		}
	}

	/**
	 *  Assert that a condition is true. Throws ZUKE_AssertException on failure.
	 **/
	protected void assertTrue(Boolean condition, String message)
	{
		if (!condition)
		{
			throw new ZUKE_AssertException(message);
		}
	}

	/**
	 *  Assert that a value is not null. Throws ZUKE_AssertException on failure.
	 **/
	protected void assertNotNull(Object value, String message)
	{
		if (value == null)
		{
			throw new ZUKE_AssertException(message);
		}
	}

	/**
	 *  Get data table attached to this step (if any).
	 **/
	protected List<List<String>> getDataTable(ZUKE_Scenario scenario)
	{
		return scenario.getDataTable(stepAsString);
	}

	/**
	 *  Get doc string attached to this step (if any).
	 **/
	protected String getDocString(ZUKE_Scenario scenario)
	{
		return scenario.getDocString(stepAsString);
	}
}
