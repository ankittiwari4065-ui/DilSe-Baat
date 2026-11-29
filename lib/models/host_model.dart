enum HostStatus { online, busy, offline }

class HostProfile {
  final String id;
  final String name;
  final int age;
  final String city;
  final String bio;
  final List<String> languages;
  final List<String> specialties;
  final double rating;
  final int totalCalls;
  final double audioRatePerMin;
  final double videoRatePerMin;
  final double chatRatePerMsg;
  final HostStatus status;
  final bool isVerified;
  final bool isApproved;
  final int avatarColorHex;
  final String moodTag;
  final double totalEarningsDemo;

  const HostProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.city,
    required this.bio,
    required this.languages,
    required this.specialties,
    required this.rating,
    required this.totalCalls,
    required this.audioRatePerMin,
    required this.videoRatePerMin,
    required this.chatRatePerMsg,
    required this.status,
    required this.isVerified,
    required this.isApproved,
    required this.avatarColorHex,
    required this.moodTag,
    required this.totalEarningsDemo,
  });

  HostProfile copyWith({
    HostStatus? status,
    bool? isVerified,
    bool? isApproved,
    double? audioRatePerMin,
    double? videoRatePerMin,
    double? totalEarningsDemo,
  }) {
    return HostProfile(
      id: id,
      name: name,
      age: age,
      city: city,
      bio: bio,
      languages: languages,
      specialties: specialties,
      rating: rating,
      totalCalls: totalCalls,
      audioRatePerMin: audioRatePerMin ?? this.audioRatePerMin,
      videoRatePerMin: videoRatePerMin ?? this.videoRatePerMin,
      chatRatePerMsg: chatRatePerMsg,
      status: status ?? this.status,
      isVerified: isVerified ?? this.isVerified,
      isApproved: isApproved ?? this.isApproved,
      avatarColorHex: avatarColorHex,
      moodTag: moodTag,
      totalEarningsDemo: totalEarningsDemo ?? this.totalEarningsDemo,
    );
  }
}
