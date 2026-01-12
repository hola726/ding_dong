class NotificationIdHelper {
  static const int _range = 500000000;

  static int getBaseId(String uuid) {
    return (uuid.hashCode.abs() % _range);
  }

  static int getReshowId(String uuid) {
    return (uuid.hashCode.abs() % _range) + _range;
  }

  static int getSnoozeId(String uuid) {
    return (uuid.hashCode.abs() % _range) + (_range * 2);
  }

  static int getLocationId(String uuid) {
    return (uuid.hashCode.abs() % _range) + (_range * 3);
  }
}
