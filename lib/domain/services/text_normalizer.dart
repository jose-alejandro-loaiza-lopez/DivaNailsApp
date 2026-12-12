/// Text normalisation shared by the application services.
String capitalizeWords(String value) {
  if (value.isEmpty) return value;
  return value
      .split(' ')
      .map((word) {
        if (word.isEmpty) return word;
        return word[0].toUpperCase() + word.substring(1).toLowerCase();
      })
      .join(' ');
}
