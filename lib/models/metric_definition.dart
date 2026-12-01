class MetricDefinition {
  const MetricDefinition({
    required this.key,
    required this.label,
    required this.hint,
    this.sample = 0,
  });

  final String key;
  final String label;
  final String hint;
  final double sample;
}

class MetricGroup {
  const MetricGroup({
    required this.title,
    required this.subtitle,
    required this.metrics,
  });

  final String title;
  final String subtitle;
  final List<MetricDefinition> metrics;
}

const metricGroups = [
  MetricGroup(
    title: 'Size',
    subtitle: 'How large the module is',
    metrics: [
      MetricDefinition(
        key: 'loc',
        label: 'Lines of Code (LOC)',
        hint: 'Total lines in the module',
        sample: 50,
      ),
      MetricDefinition(
        key: 'lOCode',
        label: 'Executable code lines',
        hint: 'Lines that contain executable statements',
        sample: 45,
      ),
      MetricDefinition(
        key: 'lOComment',
        label: 'Comment lines',
        hint: 'Lines that contain comments',
        sample: 3,
      ),
      MetricDefinition(
        key: 'lOBlank',
        label: 'Blank lines',
        hint: 'Empty lines in the module',
        sample: 2,
      ),
      MetricDefinition(
        key: 'locCodeAndComment',
        label: 'Code and comment lines',
        hint: 'Lines that mix code with comments',
        sample: 1,
      ),
    ],
  ),
  MetricGroup(
    title: 'Complexity',
    subtitle: 'How many paths and branches exist',
    metrics: [
      MetricDefinition(
        key: 'v(g)',
        label: 'Cyclomatic complexity',
        hint: 'Independent execution paths',
        sample: 5,
      ),
      MetricDefinition(
        key: 'ev(g)',
        label: 'Essential complexity',
        hint: 'Unstructured control flow',
        sample: 3,
      ),
      MetricDefinition(
        key: 'iv(g)',
        label: 'Design complexity',
        hint: 'Complexity of module calls',
        sample: 4,
      ),
      MetricDefinition(
        key: 'branchCount',
        label: 'Branch count',
        hint: 'Number of decision branches',
        sample: 9,
      ),
    ],
  ),
  MetricGroup(
    title: 'Halstead',
    subtitle: 'Operators, operands, effort, and estimated bugs',
    metrics: [
      MetricDefinition(
        key: 'n',
        label: 'Program length (N)',
        hint: 'Total operators plus operands',
        sample: 120,
      ),
      MetricDefinition(
        key: 'v',
        label: 'Volume (V)',
        hint: 'Information content of the module',
        sample: 600,
      ),
      MetricDefinition(
        key: 'l',
        label: 'Level (L)',
        hint: 'Program level, typically between 0 and 1',
        sample: 0.08,
      ),
      MetricDefinition(
        key: 'd',
        label: 'Difficulty (D)',
        hint: 'How difficult the module is to write or review',
        sample: 12,
      ),
      MetricDefinition(
        key: 'i',
        label: 'Intelligence (I)',
        hint: 'Halstead intelligence content',
        sample: 45,
      ),
      MetricDefinition(
        key: 'e',
        label: 'Effort (E)',
        hint: 'Estimated mental effort',
        sample: 7200,
      ),
      MetricDefinition(
        key: 'b',
        label: 'Bug estimate (B)',
        hint: 'Halstead delivered-bugs estimate',
        sample: 0.2,
      ),
      MetricDefinition(
        key: 't',
        label: 'Time (T)',
        hint: 'Estimated time to implement',
        sample: 400,
      ),
    ],
  ),
  MetricGroup(
    title: 'Operators and operands',
    subtitle: 'Vocabulary used in the source',
    metrics: [
      MetricDefinition(
        key: 'uniq_Op',
        label: 'Unique operators',
        hint: 'Distinct operators in the module',
        sample: 15,
      ),
      MetricDefinition(
        key: 'uniq_Opnd',
        label: 'Unique operands',
        hint: 'Distinct operands in the module',
        sample: 20,
      ),
      MetricDefinition(
        key: 'total_Op',
        label: 'Total operators',
        hint: 'Count of all operators',
        sample: 70,
      ),
      MetricDefinition(
        key: 'total_Opnd',
        label: 'Total operands',
        hint: 'Count of all operands',
        sample: 50,
      ),
    ],
  ),
];

List<MetricDefinition> get allMetrics => [
      for (final group in metricGroups) ...group.metrics,
    ];
