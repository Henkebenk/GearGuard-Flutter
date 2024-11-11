String camelCaseToReadable(String value) {
  String result = '';

  for (int i = 0; i < value.length; i++) {
    if (i > 0 && value[i].toUpperCase() == value[i]) {
      result += ' ';
    }

    result += value[i].toLowerCase();
  }

  return result[0].toUpperCase() + result.substring(1);
}
