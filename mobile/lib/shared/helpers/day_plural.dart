String dayPlural(int days) {
  if (days % 10 == 1 && days % 100 != 11) {
    return 'день';
  } else if (days > 1 && days < 5) {
    return 'дня';
  } else {
    return 'дней';
  }
}
