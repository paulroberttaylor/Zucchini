public class ZUKE_TagParser
{
	public static List<String> parseTags(String text)
	{
		List<String> tags = new List<String>();
		if (String.isBlank(text)) { return tags; }

		for (String line : text.split('\n'))
		{
			String trimmed = line.trim();
			if (trimmed.startsWith('@'))
			{
				// A line can have multiple tags: @smoke @regression
				for (String token : trimmed.split('\\s+'))
				{
					String t = token.trim();
					if (t.startsWith('@') && t.length() > 1)
					{
						tags.add(t);
					}
				}
			}
		}
		return tags;
	}
}
