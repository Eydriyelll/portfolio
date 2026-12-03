import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  // Older records remain in Firestore as a recoverable archive.
  static const contentEdition = 'graphite-2026-11';
  static Map<String, dynamic> _fresh(Map<String, dynamic> data) =>
      {...data, 'portfolioEdition': contentEdition};
  // Filter server-side and sort client-side to avoid new composite indexes.
  static Stream<List<T>> _editionStream<T>(String collection, String field,
          bool descending, T Function(DocumentSnapshot) fromDoc) =>
      _db
          .collection(collection)
          .where('portfolioEdition', isEqualTo: contentEdition)
          .snapshots()
          .map((snapshot) {
        final docs = snapshot.docs.toList();
        int value(dynamic x) => x is Timestamp
            ? x.microsecondsSinceEpoch
            : x is num
                ? x.toInt()
                : 0;
        docs.sort((a, b) {
          final result =
              value(a.data()[field]).compareTo(value(b.data()[field]));
          return result == 0
              ? a.id.compareTo(b.id)
              : descending
                  ? -result
                  : result;
        });
        return docs.map(fromDoc).toList();
      });

  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static Stream<List<EducationEntry>> educationStream() =>
      _db.collection('education').snapshots().map((snapshot) {
        final entries = snapshot.docs.map(EducationEntry.fromDoc).toList();
        entries.sort(EducationEntry.compareNewest);
        return entries;
      });
  static Future<String?> saveEducation(EducationEntry entry) async {
    try {
      final collection = _db.collection('education');
      if (entry.docId == null) {
        await collection.add(entry.toMap());
      } else {
        await collection.doc(entry.docId!).update(entry.toMap());
      }
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> removeEducation(String id) async {
    try {
      await _db.collection('education').doc(id).delete();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // PHOTOS
  static Stream<List<PhotoEntry>> photosStream() =>
      _editionStream('photos', 'uploadedAt', true, PhotoEntry.fromDoc);
  static Future<String?> addPhoto(PhotoEntry p) async {
    try {
      await _db.collection('photos').add(_fresh(p.toMap()));
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> removePhoto(String id) async {
    try {
      await _db.collection('photos').doc(id).delete();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // PROFILE
  static Stream<String?> profilePhotoStream() => _db
      .collection('settings')
      .doc('profile')
      .snapshots()
      .map((s) => s.data()?['photoUrl'] as String?);
  static Future<String?> setProfilePhoto(String url) async {
    try {
      await _db.collection('settings').doc('profile').set({'photoUrl': url});
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // SKILLS
  static Stream<List<SkillEntry>> skillsStream() =>
      _editionStream('skills', 'createdAt', false, SkillEntry.fromDoc);
  static Future<String?> addSkill(SkillEntry s) async {
    try {
      await _db.collection('skills').add(_fresh(s.toMap()));
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> updateSkill(String id, SkillEntry s) async {
    try {
      await _db
          .collection('skills')
          .doc(id)
          .update({'name': s.name, 'category': s.category});
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> removeSkill(String id) async {
    try {
      await _db.collection('skills').doc(id).delete();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // CERTIFICATES
  static Stream<List<CertEntry>> certsStream() =>
      _editionStream('certificates', 'createdAt', false, CertEntry.fromDoc);
  static Future<String?> addCert(CertEntry c) async {
    try {
      await _db.collection('certificates').add(_fresh(c.toMap()));
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> updateCert(String id, CertEntry c) async {
    try {
      await _db
          .collection('certificates')
          .doc(id)
          .update({'name': c.name, 'issuer': c.issuer, 'imageUrl': c.imageUrl});
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> removeCert(String id) async {
    try {
      await _db.collection('certificates').doc(id).delete();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // PROJECTS
  static Stream<List<ProjectEntry>> projectsStream() =>
      _editionStream('projects', 'createdAt', false, ProjectEntry.fromDoc);
  static Future<String?> addProject(ProjectEntry p) async {
    try {
      await _db.collection('projects').add(_fresh(p.toMap()));
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> updateProject(String id, ProjectEntry p) async {
    try {
      await _db.collection('projects').doc(id).update({
        'name': p.name,
        'url': p.url,
        'description': p.description,
        'status': p.status,
        'tags': p.tags
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> removeProject(String id) async {
    try {
      await _db.collection('projects').doc(id).delete();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // DESIGN + PRESENTATIONS
  static Stream<List<DesignEntry>> designsStream() =>
      _editionStream('designs', 'createdAt', true, DesignEntry.fromDoc);

  static Future<String?> addDesign(DesignEntry d) async {
    try {
      await _db.collection('designs').add(_fresh(d.toMap()));
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> updateDesign(String id, DesignEntry d) async {
    try {
      await _db.collection('designs').doc(id).update(d.toMap());
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> removeDesign(String id) async {
    try {
      await _db.collection('designs').doc(id).delete();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // HOBBIES
  static Stream<List<HobbyEntry>> hobbiesStream() =>
      _editionStream('hobbies', 'order', false, HobbyEntry.fromDoc);
  static Future<String?> addHobby(HobbyEntry h) async {
    try {
      await _db.collection('hobbies').add(_fresh(h.toMap()));
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> updateHobby(String id, HobbyEntry h) async {
    try {
      await _db
          .collection('hobbies')
          .doc(id)
          .update({'name': h.name, 'desc': h.desc});
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> removeHobby(String id) async {
    try {
      await _db.collection('hobbies').doc(id).delete();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // CONTACT
  static Stream<ContactData> contactStream() => _db
      .collection('settings')
      .doc('contact')
      .snapshots()
      .map((s) => (!s.exists || s.data() == null)
          ? ContactData()
          : ContactData.fromMap(s.data()!));
  static Future<String?> updateContact(ContactData c) async {
    try {
      await _db.collection('settings').doc('contact').set(c.toMap());
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // REVIEWS
  static Stream<List<ReviewEntry>> reviewsStream() => _db
      .collection('reviews')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(ReviewEntry.fromDoc).toList());
  static Future<String?> addReview(ReviewEntry r) async {
    try {
      await _db.collection('reviews').add(r.toMap());
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> removeReview(String id) async {
    try {
      await _db.collection('reviews').doc(id).delete();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // FAQS
  static Stream<List<FaqEntry>> faqsStream() =>
      _editionStream('faqs', 'order', false, FaqEntry.fromDoc);
  static Future<String?> addFaq(FaqEntry f) async {
    try {
      await _db.collection('faqs').add(_fresh(f.toMap()));
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> updateFaq(String id, FaqEntry f) async {
    try {
      await _db.collection('faqs').doc(id).update({
        'question': f.question,
        'answer': f.answer,
        'order': f.order,
        'category': f.category
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> removeFaq(String id) async {
    try {
      await _db.collection('faqs').doc(id).delete();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // MESSAGES
  static Future<String?> sendMessage(MessageEntry m) async {
    try {
      await _db.collection('messages').add(m.toMap());
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Stream<List<MessageEntry>> messagesStream() => _db
      .collection('messages')
      .orderBy('sentAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(MessageEntry.fromDoc).toList());
  static Future<String?> deleteMessage(String id) async {
    try {
      await _db.collection('messages').doc(id).delete();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> markMessageRead(String id) async {
    try {
      await _db.collection('messages').doc(id).update({'read': true});
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}

// ─── MODELS ──────────────────────────────────────────────────────

class PhotoEntry {
  final String? docId;
  final String publicId, url;
  final String? fileName;
  final int? width, height, bytes;
  final DateTime? uploadedAt;
  PhotoEntry(
      {this.docId,
      required this.publicId,
      required this.url,
      this.fileName,
      this.width,
      this.height,
      this.bytes,
      this.uploadedAt});
  factory PhotoEntry.fromDoc(DocumentSnapshot d) {
    final m = d.data() as Map<String, dynamic>;
    return PhotoEntry(
        docId: d.id,
        publicId: m['publicId'] ?? '',
        url: m['url'] ?? '',
        fileName: m['fileName'],
        width: m['width'],
        height: m['height'],
        bytes: m['bytes'],
        uploadedAt: (m['uploadedAt'] as Timestamp?)?.toDate());
  }
  Map<String, dynamic> toMap() => {
        'publicId': publicId,
        'url': url,
        'fileName': fileName,
        'width': width,
        'height': height,
        'bytes': bytes,
        'uploadedAt': uploadedAt != null
            ? Timestamp.fromDate(uploadedAt!)
            : FieldValue.serverTimestamp()
      };
  String get thumbnailUrl =>
      'https://res.cloudinary.com/diut63biv/image/upload/w_600,c_limit,q_auto/$publicId';
  String get name => fileName ?? publicId.split('/').last;
}

class SkillEntry {
  final String? docId;
  final String name, category;
  SkillEntry({this.docId, required this.name, required this.category});
  factory SkillEntry.fromDoc(DocumentSnapshot d) {
    final m = d.data() as Map<String, dynamic>;
    return SkillEntry(
        docId: d.id,
        name: m['name'] ?? '',
        category: m['category'] ?? 'Other Skills');
  }
  Map<String, dynamic> toMap() => {
        'name': name,
        'category': category,
        'createdAt': FieldValue.serverTimestamp()
      };
}

class CertEntry {
  final String? docId;
  final String name, issuer;
  final String? imageUrl;
  CertEntry(
      {this.docId, required this.name, required this.issuer, this.imageUrl});
  factory CertEntry.fromDoc(DocumentSnapshot d) {
    final m = d.data() as Map<String, dynamic>;
    return CertEntry(
        docId: d.id,
        name: m['name'] ?? '',
        issuer: m['issuer'] ?? 'Other',
        imageUrl: m['imageUrl'] as String?);
  }
  Map<String, dynamic> toMap() => {
        'name': name,
        'issuer': issuer,
        'imageUrl': imageUrl,
        'createdAt': FieldValue.serverTimestamp()
      };
  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
}

class ProjectEntry {
  final String? docId;
  final String name, url, description, status;
  final List<String> tags;
  ProjectEntry(
      {this.docId,
      required this.name,
      required this.url,
      required this.description,
      this.status = 'Live',
      this.tags = const []});
  factory ProjectEntry.fromDoc(DocumentSnapshot d) {
    final m = d.data() as Map<String, dynamic>;
    return ProjectEntry(
        docId: d.id,
        name: m['name'] ?? '',
        url: m['url'] ?? '',
        description: m['description'] ?? '',
        status: m['status'] ?? 'Live',
        tags: List<String>.from(m['tags'] ?? []));
  }
  Map<String, dynamic> toMap() => {
        'name': name,
        'url': url,
        'description': description,
        'status': status,
        'tags': tags,
        'createdAt': FieldValue.serverTimestamp()
      };
}

class DesignEntry {
  final String? docId;
  final String title;
  final String type;
  final String publicId;
  final String url;
  final String thumbnailUrl;
  final int pageCount;
  final DateTime? createdAt;

  DesignEntry({
    this.docId,
    required this.title,
    required this.type,
    required this.publicId,
    required this.url,
    required this.thumbnailUrl,
    this.pageCount = 1,
    this.createdAt,
  });

  factory DesignEntry.fromDoc(DocumentSnapshot d) {
    final m = d.data() as Map<String, dynamic>;
    return DesignEntry(
      docId: d.id,
      title: m['title'] ?? '',
      type: m['type'] ?? 'Graphic',
      publicId: m['publicId'] ?? '',
      url: m['url'] ?? '',
      thumbnailUrl: m['thumbnailUrl'] ?? '',
      pageCount: (m['pageCount'] ?? 1).toInt(),
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'type': type,
        'publicId': publicId,
        'url': url,
        'thumbnailUrl': thumbnailUrl,
        'pageCount': pageCount,
        'createdAt': createdAt != null
            ? Timestamp.fromDate(createdAt!)
            : FieldValue.serverTimestamp(),
      };
}

class HobbyEntry {
  final String? docId;
  final String name, desc;
  final int order;
  HobbyEntry(
      {this.docId, required this.name, required this.desc, this.order = 99});
  factory HobbyEntry.fromDoc(DocumentSnapshot d) {
    final m = d.data() as Map<String, dynamic>;
    return HobbyEntry(
        docId: d.id,
        name: m['name'] ?? '',
        desc: m['desc'] ?? '',
        order: m['order'] ?? 99);
  }
  Map<String, dynamic> toMap() => {
        'name': name,
        'desc': desc,
        'order': order,
        'createdAt': FieldValue.serverTimestamp()
      };
}

class ContactData {
  final String email, phone, address, instagram, facebook;
  ContactData(
      {this.email = 'araos.adriel06@gmail.com',
      this.phone = '09493441883',
      this.address = 'Santa Rosa, Laguna, Philippines',
      this.instagram = 'https://www.instagram.com/iitzme_eydriyel/',
      this.facebook = 'https://www.facebook.com/adriel.araos.2024'});
  factory ContactData.fromMap(Map<String, dynamic> m) => ContactData(
      email: m['email'] ?? 'araos.adriel06@gmail.com',
      phone: m['phone'] ?? '09493441883',
      address: m['address'] ?? 'Santa Rosa, Laguna, Philippines',
      instagram: m['instagram'] ?? 'https://www.instagram.com/iitzme_eydriyel/',
      facebook: m['facebook'] ?? 'https://www.facebook.com/adriel.araos.2024');
  Map<String, dynamic> toMap() => {
        'email': email,
        'phone': phone,
        'address': address,
        'instagram': instagram,
        'facebook': facebook
      };
}

class ReviewEntry {
  final String? docId;
  final String name;
  final String comment;
  final int rating;
  final DateTime? createdAt;

  ReviewEntry(
      {this.docId,
      required this.name,
      required this.comment,
      required this.rating,
      this.createdAt});

  factory ReviewEntry.fromDoc(DocumentSnapshot d) {
    final m = d.data() as Map<String, dynamic>;
    return ReviewEntry(
      docId: d.id,
      name: m['name'] ?? 'Client',
      comment: m['comment'] ?? '',
      rating: (m['rating'] ?? 5).toInt(),
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'comment': comment,
        'rating': rating,
        'createdAt': createdAt != null
            ? Timestamp.fromDate(createdAt!)
            : FieldValue.serverTimestamp(),
      };
}

class FaqEntry {
  final String? docId;
  final String question;
  final String answer;
  final int order;
  final String category;

  FaqEntry(
      {this.docId,
      required this.question,
      required this.answer,
      this.order = 99,
      String category = 'General'})
      : category = normalizeCategory(category);

  static String normalizeCategory(Object? value) {
    final name =
        value is String ? value.trim().replaceAll(RegExp(r'\s+'), ' ') : '';
    return name.isEmpty || name.toLowerCase() == 'general' ? 'General' : name;
  }

  factory FaqEntry.fromDoc(DocumentSnapshot d) {
    final m = d.data() as Map<String, dynamic>;
    return FaqEntry(
      docId: d.id,
      question: m['question'] ?? '',
      category: normalizeCategory(m['category']),
      answer: m['answer'] ?? '',
      order: (m['order'] ?? 99).toInt(),
    );
  }

  Map<String, dynamic> toMap() => {
        'question': question,
        'answer': answer,
        'order': order,
        'category': category,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

class MessageEntry {
  final String? docId;
  final String name, email, service, message;
  final DateTime? sentAt;
  final bool read;

  MessageEntry(
      {this.docId,
      required this.name,
      required this.email,
      required this.service,
      required this.message,
      this.sentAt,
      this.read = false});

  factory MessageEntry.fromDoc(DocumentSnapshot d) {
    final m = d.data() as Map<String, dynamic>;
    return MessageEntry(
      docId: d.id,
      name: m['name'] ?? '',
      email: m['email'] ?? '',
      service: m['service'] ?? '',
      message: m['message'] ?? '',
      sentAt: (m['sentAt'] as Timestamp?)?.toDate(),
      read: m['read'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'service': service,
        'message': message,
        'read': read,
        'sentAt': sentAt != null
            ? Timestamp.fromDate(sentAt!)
            : FieldValue.serverTimestamp(),
      };
}

class EducationEntry {
  final String? docId;
  final String school, degree, level;
  final int startYear;
  final int? endYear;
  const EducationEntry(
      {this.docId,
      required this.school,
      required this.degree,
      required this.level,
      required this.startYear,
      this.endYear});
  String get period => '$startYear – ${endYear ?? 'Ongoing'}';
  static int compareNewest(EducationEntry a, EducationEntry b) {
    final byEnd = (b.endYear ?? 9999).compareTo(a.endYear ?? 9999);
    if (byEnd != 0) return byEnd;
    final byStart = b.startYear.compareTo(a.startYear);
    return byStart != 0 ? byStart : (a.docId ?? '').compareTo(b.docId ?? '');
  }

  factory EducationEntry.fromDoc(DocumentSnapshot d) {
    final m = d.data() as Map<String, dynamic>;
    return EducationEntry(
        docId: d.id,
        school: m['school'] as String? ?? '',
        degree: m['degree'] as String? ?? '',
        level: m['level'] as String? ?? '',
        startYear: (m['startYear'] as num?)?.toInt() ?? 0,
        endYear: (m['endYear'] as num?)?.toInt());
  }
  Map<String, dynamic> toMap() => {
        'school': school,
        'degree': degree,
        'level': level,
        'startYear': startYear,
        'endYear': endYear
      };
  Map<String, String> get timeline =>
      {'school': school, 'degree': degree, 'level': level, 'period': period};
}
