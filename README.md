# Zucchini

Behaviour Driven Development (BDD) for Salesforce.com (SFDC)

Zucchini ("Zuke") is a complete BDD testing framework for the Salesforce platform. Write Feature files in Gherkin syntax and execute them as Apex tests.

## Features

### Core (Original)
- **Gherkin parsing** -- Feature, Scenario, Given/When/Then/And/But
- **Regex step matching** -- Reusable step classes with pattern matching
- **Auto-generated step templates** -- Missing steps generate skeleton classes
- **Shared scenario context** -- Steps communicate via `scenarioValuesbyNameMap`
- **Safe assertions** -- `ZUKE_AssertException` avoids fatal `System.AssertException`

### New in v2.0
- **Scenario Outlines with Examples tables** -- Parameterized test scenarios
- **Data Tables** -- Tabular data attached to steps (`|col1|col2|` syntax)
- **Doc Strings** -- Multi-line text blocks (`"""` delimiters) attached to steps
- **Background** -- Shared Given steps applied to all scenarios in a feature
- **Tags** -- `@tag` annotations on features and scenarios for filtering
- **Tag filtering** -- Run only scenarios matching specific tags
- **Abstract base step class** -- `ZUKE_AbstractStep` reduces boilerplate
- **Before/After hooks** -- `ZUKE_HookRegistry` for setup/teardown at feature and scenario level
- **Test reporter** -- `ZUKE_TestReporter` for structured debug log output
- **Enhanced assertions** -- `assertEquals`, `assertTrue`, `assertFalse`, `assertNotNull`, `assertNull`, `assertContains`, `fail`

## Quick Start

### 1. Create a Feature File (Static Resource)

```gherkin
@smoke
Feature: Account Management
    Background:
        Given I am logged in as an admin

    Scenario: Create an account
        Given I have the account name "Acme Corp"
        When I create the account
        Then the account should exist

    @parameterized
    Scenario Outline: Create multiple accounts
        Given I have the account name "<name>"
        When I create the account
        Then the account should have <employees> employees

    Examples:
        | name     | employees |
        | Acme     | 100       |
        | Globex   | 500       |

    Scenario: Create account with details
        Given I have account details:
            | field    | value      |
            | Name     | Test Corp  |
            | Industry | Technology |
        When I create the account from details
        Then the account should exist
```

### 2. Create Step Classes

**Using the abstract base class (recommended):**

```apex
@isTest
public class AccountExistsStep extends ZUKE_AbstractStep {
    public String getTargetFeatureName() { return 'AccountManagementFeature'; }
    public ZUKE_StepTypeEnum getType() { return ZUKE_StepTypeEnum.THEN_STEP; }
    public List<String> getMatchableRegexList() {
        return new List<String>{ '^the account should exist$' };
    }
    protected void doInitialize(Matcher matcher) {
        // No dynamic values to extract
    }
    protected Boolean doTest(ZUKE_Scenario scenario) {
        String accountName = (String) getValue(scenario, 'accountName');
        assertNotNull(accountName, 'Account name must be set by a previous step');
        List<Account> accounts = [SELECT Id FROM Account WHERE Name = :accountName];
        assertTrue(accounts.size() > 0, 'Account should exist: ' + accountName);
        return true;
    }
}
```

**Using the original interface:**

```apex
@isTest
public class AccountExistsStep implements ZUKE_Step {
    private String stepAsString;
    public String getTargetFeatureName() { return 'AccountManagementFeature'; }
    public String getStepAsString() { return stepAsString; }
    public ZUKE_StepTypeEnum getType() { return ZUKE_StepTypeEnum.THEN_STEP; }
    public List<String> getMatchableRegexList() {
        return new List<String>{ '^the account should exist$' };
    }
    public void initialize(String stepAsString) {
        this.stepAsString = stepAsString;
    }
    public Boolean test(ZUKE_Scenario scenario) {
        // test logic here
        return true;
    }
}
```

### 3. Run the Feature Test

```apex
@isTest
private class AccountManagementFeatureTest {
    @isTest
    static void testAllScenarios() {
        ZUKE_Feature.test('AccountManagementFeature');
    }

    @isTest
    static void testSmokeOnly() {
        ZUKE_Feature.test('AccountManagementFeature', new Set<String>{ '@smoke' });
    }
}
```

### 4. Use Hooks for Setup/Teardown

```apex
@isTest
private class MyFeatureTest {
    @isTest
    static void testWithHooks() {
        ZUKE_TestReporter reporter = new ZUKE_TestReporter();
        ZUKE_HookRegistry.registerBeforeFeature(reporter);
        ZUKE_HookRegistry.registerAfterFeature(reporter);
        ZUKE_HookRegistry.registerBeforeScenario(reporter);
        ZUKE_HookRegistry.registerAfterScenario(reporter);

        ZUKE_Feature.test('MyFeature');
    }
}
```

### 5. Access Data Tables and Doc Strings in Steps

```apex
// In a step's test() method:
public Boolean test(ZUKE_Scenario scenario) {
    // Access data table
    List<List<String>> table = scenario.getDataTable(stepAsString);
    // table[0] = header row, table[1..n] = data rows

    // Access doc string
    String docString = scenario.getDocString(stepAsString);

    return true;
}
```

## Architecture

```
ZUKE_Feature                    -- Loads feature files, orchestrates test execution
  ZUKE_FeatureParser            -- Parses feature text into sections
  ZUKE_FeatureSection           -- Represents a parsed section (Scenario or Outline)
  ZUKE_ScenarioOutline          -- Expands Scenario Outlines into individual Scenarios
  ZUKE_Scenario                 -- Parses and executes individual scenarios
    ZUKE_StepListExtractionHelper -- Extracts Given/When/Then steps from text
    ZUKE_StepListConversionHelper -- Matches step text to Step class implementations
      ZUKE_MatchableStepCache   -- Caches step classes by feature/type/regex
        ZUKE_StepDao            -- Discovers Step classes via reflection
  ZUKE_TagParser                -- Parses @tag annotations
  ZUKE_HookRegistry             -- Before/After hooks for features and scenarios
  ZUKE_TestReporter             -- Structured test result reporting
ZUKE_Step (interface)           -- Contract for step implementations
ZUKE_AbstractStep               -- Abstract base class reducing boilerplate
ZUKE_AssertHelper               -- Safe assertion utilities
```

## Samples

The sample files, prefixed with `ZAMP_`, provide directions on how Zucchini can be put to use.

- `src/classes/ZAMP_ZucchiniConsumptionFeatureTest.cls` -- Entry point for the sample feature
- `src/classes/ZAMP_*Step.cls` -- Sample step implementations
- `src/staticresources/ZAMP_ZucchiniConsumptionFeature.resource` -- Original sample feature file
- `src/staticresources/ZAMP_ZucchiniShowcaseFeature.resource` -- Showcase of all new features

## Gherkin Support Matrix

| Feature | Supported |
|---------|-----------|
| Feature | Yes |
| Scenario | Yes |
| Scenario Outline + Examples | Yes (new) |
| Background | Yes (new) |
| Given / When / Then | Yes |
| And / But | Yes |
| Or | No (by design) |
| Tags (@tag) | Yes (new) |
| Data Tables | Yes (new) |
| Doc Strings (""") | Yes (new) |
| Comments (#) | No |

## License

MIT
