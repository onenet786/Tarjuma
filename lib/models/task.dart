class Task {
  final String id;
  final String title;
  final String titleUrdu;
  final String description;
  final String descriptionUrdu;
  final String type; // 'transcription', 'image_label', 'voice_record', 'validation'
  final int rewardCoins;
  final String rewardCurrency;
  final int rewardAmount;
  final String status; // 'available', 'in_progress', 'completed', 'verified'
  final String partnerName;
  final String? instructions;
  final String? sampleUrl;
  final DateTime? deadline;
  final int estimatedMinutes;

  Task({
    required this.id,
    required this.title,
    required this.titleUrdu,
    required this.description,
    required this.descriptionUrdu,
    required this.type,
    required this.rewardCoins,
    this.rewardCurrency = 'PKR',
    this.rewardAmount = 0,
    this.status = 'available',
    required this.partnerName,
    this.instructions,
    this.sampleUrl,
    this.deadline,
    required this.estimatedMinutes,
  });

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        titleUrdu: json['titleUrdu'] as String,
        description: json['description'] as String,
        descriptionUrdu: json['descriptionUrdu'] as String,
        type: json['type'] as String,
        rewardCoins: json['rewardCoins'] as int,
        rewardCurrency: json['rewardCurrency'] as String? ?? 'PKR',
        rewardAmount: json['rewardAmount'] as int? ?? 0,
        status: json['status'] as String? ?? 'available',
        partnerName: json['partnerName'] as String,
        instructions: json['instructions'] as String?,
        sampleUrl: json['sampleUrl'] as String?,
        deadline: json['deadline'] != null
            ? DateTime.parse(json['deadline'] as String)
            : null,
        estimatedMinutes: json['estimatedMinutes'] as int,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'titleUrdu': titleUrdu,
        'description': description,
        'descriptionUrdu': descriptionUrdu,
        'type': type,
        'rewardCoins': rewardCoins,
        'rewardCurrency': rewardCurrency,
        'rewardAmount': rewardAmount,
        'status': status,
        'partnerName': partnerName,
        'instructions': instructions,
        'sampleUrl': sampleUrl,
        'deadline': deadline?.toIso8601String(),
        'estimatedMinutes': estimatedMinutes,
      };
}
