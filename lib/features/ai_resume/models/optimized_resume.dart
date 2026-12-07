class OptimizedResume {
  final PersonalDetails personalDetails;
  final String? professionalSummary;
  final List<String> technicalSkills;
  final Map<String, List<String>> categorizedSkills;
  final List<String> softSkills;
  final List<ResumeExperience> workExperience;
  final List<ResumeProject> projects;
  final List<ResumeEducation> education;
  final List<ResumeCertification> certifications;
  final List<String> achievements;
  final ResumePdfInfo pdfInfo;

  const OptimizedResume({
    required this.personalDetails,
    this.professionalSummary,
    this.technicalSkills = const [],
    this.categorizedSkills = const {},
    this.softSkills = const [],
    this.workExperience = const [],
    this.projects = const [],
    this.education = const [],
    this.certifications = const [],
    this.achievements = const [],
    required this.pdfInfo,
  });

  bool get hasContent =>
      personalDetails.name.isNotEmpty ||
      (professionalSummary != null && professionalSummary!.isNotEmpty) ||
      technicalSkills.isNotEmpty ||
      workExperience.isNotEmpty ||
      projects.isNotEmpty ||
      achievements.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'personalDetails': personalDetails.toJson(),
        if (professionalSummary != null)
          'professionalSummary': professionalSummary,
        'technicalSkills': technicalSkills,
        'categorizedSkills': categorizedSkills,
        'softSkills': softSkills,
        'workExperience': workExperience.map((e) => e.toJson()).toList(),
        'projects': projects.map((e) => e.toJson()).toList(),
        'education': education.map((e) => e.toJson()).toList(),
        'certifications': certifications.map((e) => e.toJson()).toList(),
        'achievements': achievements,
        'pdfInfo': pdfInfo.toJson(),
      };

  factory OptimizedResume.fromJson(Map<String, dynamic> json) {
    // Check if the resume payload is nested inside 'data' or 'resume' or 'optimizedResume'
    Map<String, dynamic> root = json;
    if (json['resume'] is Map<String, dynamic>) {
      root = Map<String, dynamic>.from(json['resume'] as Map);
    } else if (json['optimizedResume'] is Map<String, dynamic>) {
      root = Map<String, dynamic>.from(json['optimizedResume'] as Map);
    } else if (json['data'] is Map<String, dynamic>) {
      final dataMap = Map<String, dynamic>.from(json['data'] as Map);
      if (dataMap['resume'] is Map<String, dynamic>) {
        root = Map<String, dynamic>.from(dataMap['resume'] as Map);
      } else {
        root = dataMap;
      }
    }

    // 1. Personal details
    PersonalDetails personal;
    if (root['personalDetails'] is Map) {
      personal = PersonalDetails.fromJson(
          Map<String, dynamic>.from(root['personalDetails'] as Map));
    } else if (root['contact'] is Map) {
      personal = PersonalDetails.fromJson(
          Map<String, dynamic>.from(root['contact'] as Map));
    } else {
      personal = PersonalDetails.fromJson(root);
    }

    // 2. Professional summary
    final summary = root['professionalSummary']?.toString() ??
        root['summary']?.toString() ??
        root['profile']?.toString() ??
        root['about']?.toString();

    // 3. Skills (technical, categorized, soft)
    List<String> techSkills = [];
    Map<String, List<String>> catSkills = {};
    List<String> soft = [];

    final rawSkills = root['skills'] ?? root['technicalSkills'];
    if (rawSkills is List) {
      techSkills = rawSkills.map((e) => e.toString().trim()).toList();
    } else if (rawSkills is Map) {
      rawSkills.forEach((key, val) {
        if (key.toString().toLowerCase().contains('soft')) {
          if (val is List) {
            soft.addAll(val.map((e) => e.toString().trim()));
          }
        } else {
          if (val is List) {
            final list = val.map((e) => e.toString().trim()).toList();
            catSkills[key.toString()] = list;
            techSkills.addAll(list);
          }
        }
      });
    }

    if (root['softSkills'] is List) {
      soft = (root['softSkills'] as List)
          .map((e) => e.toString().trim())
          .toList();
    }

    // 4. Work Experience
    final rawExp = root['workExperience'] ??
        root['experience'] ??
        root['employmentHistory'];
    List<ResumeExperience> experiences = [];
    if (rawExp is List) {
      experiences = rawExp
          .whereType<Map>()
          .map((e) => ResumeExperience.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    // 5. Projects
    final rawProjects = root['projects'] ?? root['personalProjects'];
    List<ResumeProject> projectsList = [];
    if (rawProjects is List) {
      projectsList = rawProjects
          .whereType<Map>()
          .map((e) => ResumeProject.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    // 6. Education
    final rawEdu = root['education'] ?? root['academicBackground'];
    List<ResumeEducation> eduList = [];
    if (rawEdu is List) {
      eduList = rawEdu
          .whereType<Map>()
          .map((e) => ResumeEducation.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    // 7. Certifications
    final rawCerts = root['certifications'] ?? root['certificates'];
    List<ResumeCertification> certList = [];
    if (rawCerts is List) {
      certList = rawCerts
          .whereType<Map>()
          .map((e) => ResumeCertification.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    // 8. Achievements
    final rawAchievements = root['achievements'] ?? root['awards'];
    List<String> achievementsList = [];
    if (rawAchievements is List) {
      achievementsList = rawAchievements
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    // 9. PDF Info
    final rawPdf = root['pdfInfo'] ?? root['pdf'] ?? json['pdfInfo'] ?? json['pdf'];
    ResumePdfInfo pdf;
    if (rawPdf is Map) {
      pdf = ResumePdfInfo.fromJson(Map<String, dynamic>.from(rawPdf));
    } else {
      pdf = ResumePdfInfo(
        downloadUrl: root['pdfUrl']?.toString() ??
            root['downloadUrl']?.toString() ??
            json['pdfUrl']?.toString() ??
            json['downloadUrl']?.toString(),
        fileName: root['fileName']?.toString() ??
            json['fileName']?.toString() ??
            '${personal.name.replaceAll(' ', '_')}_Optimized_Resume.pdf',
        pageCount: (root['pageCount'] as num?)?.toInt() ?? 1,
        pageSize: root['pageSize']?.toString() ?? 'A4',
        isValid: root['isValid'] == true || root['valid'] != false,
      );
    }

    return OptimizedResume(
      personalDetails: personal,
      professionalSummary: summary,
      technicalSkills: techSkills,
      categorizedSkills: catSkills,
      softSkills: soft,
      workExperience: experiences,
      projects: projectsList,
      education: eduList,
      certifications: certList,
      achievements: achievementsList,
      pdfInfo: pdf,
    );
  }
}

class PersonalDetails {
  final String name;
  final String? email;
  final String? phone;
  final String? location;
  final String? linkedin;
  final String? github;
  final String? website;

  const PersonalDetails({
    required this.name,
    this.email,
    this.phone,
    this.location,
    this.linkedin,
    this.github,
    this.website,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        if (location != null) 'location': location,
        if (linkedin != null) 'linkedin': linkedin,
        if (github != null) 'github': github,
        if (website != null) 'website': website,
      };

  factory PersonalDetails.fromJson(Map<String, dynamic> json) {
    return PersonalDetails(
      name: json['name']?.toString() ??
          json['fullName']?.toString() ??
          json['candidateName']?.toString() ??
          '',
      email: json['email']?.toString(),
      phone: json['phone']?.toString() ?? json['phoneNumber']?.toString(),
      location: json['location']?.toString() ??
          json['city']?.toString() ??
          json['address']?.toString(),
      linkedin: json['linkedin']?.toString() ?? json['linkedIn']?.toString(),
      github: json['github']?.toString() ?? json['gitHub']?.toString(),
      website: json['website']?.toString() ??
          json['portfolio']?.toString() ??
          json['url']?.toString(),
    );
  }
}

class ResumeExperience {
  final String role;
  final String company;
  final String? location;
  final String? startDate;
  final String? endDate;
  final bool isCurrent;
  final List<String> bulletPoints;

  const ResumeExperience({
    required this.role,
    required this.company,
    this.location,
    this.startDate,
    this.endDate,
    this.isCurrent = false,
    this.bulletPoints = const [],
  });

  Map<String, dynamic> toJson() => {
        'role': role,
        'company': company,
        if (location != null) 'location': location,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
        'isCurrent': isCurrent,
        'bulletPoints': bulletPoints,
      };

  factory ResumeExperience.fromJson(Map<String, dynamic> json) {
    List<String> bullets = [];
    final rawBullets = json['bulletPoints'] ??
        json['highlights'] ??
        json['responsibilities'] ??
        json['achievements'] ??
        json['points'];
    if (rawBullets is List) {
      bullets = rawBullets.map((e) => e.toString().trim()).toList();
    } else if (json['description'] != null) {
      bullets = json['description']
          .toString()
          .split(RegExp(r'\n+|\s*•\s*'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return ResumeExperience(
      role: json['role']?.toString() ??
          json['title']?.toString() ??
          json['position']?.toString() ??
          'Role',
      company: json['company']?.toString() ??
          json['organization']?.toString() ??
          json['companyName']?.toString() ??
          '',
      location: json['location']?.toString(),
      startDate: json['startDate']?.toString() ?? json['from']?.toString(),
      endDate: json['endDate']?.toString() ?? json['to']?.toString(),
      isCurrent: json['isCurrent'] == true ||
          json['current'] == true ||
          (json['endDate']?.toString().toLowerCase().contains('present') ??
              false),
      bulletPoints: bullets,
    );
  }
}

class ResumeProject {
  final String title;
  final String? description;
  final List<String> technologies;
  final List<String> bulletPoints;
  final String? link;

  const ResumeProject({
    required this.title,
    this.description,
    this.technologies = const [],
    this.bulletPoints = const [],
    this.link,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        if (description != null) 'description': description,
        'technologies': technologies,
        'bulletPoints': bulletPoints,
        if (link != null) 'link': link,
      };

  factory ResumeProject.fromJson(Map<String, dynamic> json) {
    List<String> techs = [];
    final rawTechs = json['technologies'] ?? json['techStack'] ?? json['tools'];
    if (rawTechs is List) {
      techs = rawTechs.map((e) => e.toString().trim()).toList();
    } else if (rawTechs is String) {
      techs = rawTechs.split(',').map((e) => e.trim()).toList();
    }

    List<String> bullets = [];
    final rawBullets =
        json['bulletPoints'] ?? json['highlights'] ?? json['points'];
    if (rawBullets is List) {
      bullets = rawBullets.map((e) => e.toString().trim()).toList();
    } else if (json['description'] != null) {
      final desc = json['description'].toString();
      bullets = desc
          .split(RegExp(r'\n+|\s*•\s*'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return ResumeProject(
      title: json['title']?.toString() ??
          json['name']?.toString() ??
          json['projectName']?.toString() ??
          'Project',
      description: json['description']?.toString(),
      technologies: techs,
      bulletPoints: bullets,
      link: json['link']?.toString() ??
          json['url']?.toString() ??
          json['github']?.toString(),
    );
  }
}

class ResumeEducation {
  final String institution;
  final String degree;
  final String? fieldOfStudy;
  final String? startDate;
  final String? endDate;
  final String? grade;

  const ResumeEducation({
    required this.institution,
    required this.degree,
    this.fieldOfStudy,
    this.startDate,
    this.endDate,
    this.grade,
  });

  Map<String, dynamic> toJson() => {
        'institution': institution,
        'degree': degree,
        if (fieldOfStudy != null) 'fieldOfStudy': fieldOfStudy,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
        if (grade != null) 'grade': grade,
      };

  factory ResumeEducation.fromJson(Map<String, dynamic> json) {
    return ResumeEducation(
      institution: json['institution']?.toString() ??
          json['university']?.toString() ??
          json['college']?.toString() ??
          json['school']?.toString() ??
          '',
      degree: json['degree']?.toString() ?? '',
      fieldOfStudy:
          json['fieldOfStudy']?.toString() ?? json['major']?.toString(),
      startDate: json['startDate']?.toString() ?? json['from']?.toString(),
      endDate: json['endDate']?.toString() ?? json['to']?.toString(),
      grade: json['grade']?.toString() ??
          json['gpa']?.toString() ??
          json['score']?.toString(),
    );
  }
}

class ResumeCertification {
  final String name;
  final String? issuer;
  final String? date;
  final String? url;

  const ResumeCertification({
    required this.name,
    this.issuer,
    this.date,
    this.url,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        if (issuer != null) 'issuer': issuer,
        if (date != null) 'date': date,
        if (url != null) 'url': url,
      };

  factory ResumeCertification.fromJson(Map<String, dynamic> json) {
    return ResumeCertification(
      name: json['name']?.toString() ??
          json['title']?.toString() ??
          json['certification']?.toString() ??
          '',
      issuer: json['issuer']?.toString() ??
          json['organization']?.toString() ??
          json['authority']?.toString(),
      date: json['date']?.toString() ??
          json['issued']?.toString() ??
          json['year']?.toString(),
      url: json['url']?.toString() ?? json['link']?.toString(),
    );
  }
}

class ResumePdfInfo {
  final String? downloadUrl;
  final String? cloudUrl;
  final String fileName;
  final int pageCount;
  final String pageSize;
  final bool isValid;

  const ResumePdfInfo({
    this.downloadUrl,
    this.cloudUrl,
    required this.fileName,
    this.pageCount = 1,
    this.pageSize = 'A4',
    this.isValid = true,
  });

  Map<String, dynamic> toJson() => {
        if (downloadUrl != null) 'downloadUrl': downloadUrl,
        if (cloudUrl != null) 'cloudUrl': cloudUrl,
        'fileName': fileName,
        'pageCount': pageCount,
        'pageSize': pageSize,
        'isValid': isValid,
      };

  factory ResumePdfInfo.fromJson(Map<String, dynamic> json) {
    return ResumePdfInfo(
      downloadUrl: json['downloadUrl']?.toString() ??
          json['url']?.toString() ??
          json['pdfUrl']?.toString(),
      cloudUrl: json['cloudUrl']?.toString() ??
          json['pdfUrl']?.toString() ??
          json['secure_url']?.toString(),
      fileName: json['fileName']?.toString() ??
          json['filename']?.toString() ??
          json['name']?.toString() ??
          'Optimized_Resume.pdf',
      pageCount: (json['pageCount'] as num?)?.toInt() ??
          (json['pages'] as num?)?.toInt() ??
          1,
      pageSize: json['pageSize']?.toString() ?? 'A4',
      isValid: json['isValid'] == true ||
          json['valid'] != false && json['isOnePage'] != false,
    );
  }
}
