/// The 14 form inputs. Names and ranges must match the API contract
/// (StudentInput in backend/main.py).
class FormFieldSpec {
  const FormFieldSpec.number(
    this.name,
    this.label,
    this.min,
    this.max, {
    this.hint,
  }) : options = null;

  const FormFieldSpec.choice(
    this.name,
    this.label,
    Map<Object, String> this.options, {
    this.hint,
  }) : min = null,
       max = null;

  final String name; // key sent to the API
  final String label; // text shown to the user
  final String? hint;
  final int? min;
  final int? max;

  /// Value sent to the API -> text shown to the user. Null for typed numbers.
  final Map<Object, String>? options;
}

const _yesNo = <Object, String>{'yes': 'Yes', 'no': 'No'};

const _education = <Object, String>{
  0: 'None',
  1: 'Primary (up to grade 4)',
  2: 'Grades 5 to 9',
  3: 'Secondary',
  4: 'Higher education',
};

const formFields = <FormFieldSpec>[
  FormFieldSpec.number(
    'G1',
    'First period grade',
    0,
    20,
    hint: '0 to 20, where 10 is passing',
  ),
  FormFieldSpec.number('age', 'Age', 15, 22, hint: '15 to 22'),
  FormFieldSpec.choice('failures', 'Past class failures', {
    0: 'None',
    1: '1',
    2: '2',
    3: '3 or more',
  }),
  FormFieldSpec.choice('studytime', 'Weekly study time', {
    1: 'Less than 2 hours',
    2: '2 to 5 hours',
    3: '5 to 10 hours',
    4: 'More than 10 hours',
  }),
  FormFieldSpec.choice('traveltime', 'Travel time to school', {
    1: 'Less than 15 minutes',
    2: '15 to 30 minutes',
    3: '30 minutes to 1 hour',
    4: 'More than 1 hour',
  }),
  FormFieldSpec.choice('goout', 'Goes out with friends', {
    1: 'Very rarely',
    2: 'Rarely',
    3: 'Sometimes',
    4: 'Often',
    5: 'Very often',
  }),
  FormFieldSpec.choice('Medu', "Mother's education", _education),
  FormFieldSpec.choice('Fedu', "Father's education", _education),
  FormFieldSpec.choice('higher', 'Plans to take higher education', _yesNo),
  FormFieldSpec.choice('schoolsup', 'Gets extra support from school', _yesNo),
  FormFieldSpec.choice('famsup', 'Gets study support from family', _yesNo),
  FormFieldSpec.choice(
    'paid',
    'Takes extra paid classes in the subject',
    _yesNo,
  ),
  FormFieldSpec.choice(
    'activities',
    'Joins extracurricular activities',
    _yesNo,
  ),
  FormFieldSpec.choice('internet', 'Has internet at home', _yesNo),
];

/// Returns an error message, or null if the typed number is valid.
String? validateNumber(String? text, int min, int max) {
  final value = text?.trim() ?? '';
  if (value.isEmpty) return 'This field is required.';
  final number = int.tryParse(value);
  if (number == null || number < min || number > max) {
    return 'Enter a whole number from $min to $max.';
  }
  return null;
}
