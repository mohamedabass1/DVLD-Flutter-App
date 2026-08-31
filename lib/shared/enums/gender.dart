// PersonDto مُعرَّف في الـ OpenAPI كـ integer بدون Enum فعلي (انظر القسم 0.7).
// الافتراض الحالي: 0 = Male, 1 = Female.
enum Gender {
  male(0, 'ذكر'),
  female(1, 'أنثى');

  final int value;
  final String labelAr;

  const Gender(this.value, this.labelAr);

  static Gender fromInt(int? value) {
    return Gender.values.firstWhere(
      (g) => g.value == value,
      orElse: () => Gender.male,
    );
  }

  int toJson() => value;
}
