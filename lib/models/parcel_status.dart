enum ParcelStatus {
  registered('Бүртгүүлсэн'),
  inWarehouse('Агуулахад ирсэн'),
  inTransit('Тээвэрлэж байна'),
  arrived('УБ-д ирсэн'),
  delivered('Олгосон');

  const ParcelStatus(this.label);
  final String label;

  ParcelStatus? get next =>
      index + 1 < values.length ? values[index + 1] : null;
}
