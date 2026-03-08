import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;

class AiService {
  static const String _apiUrl = 'https://api.anthropic.com/v1/messages';
  static const String _model = 'claude-haiku-4-5-20251001';

  static Future<Map<String, dynamic>> analyzeComplaint(String issue, String address) async {
    return _localFallback(issue);
  }

  static Future<String> chatbotReply(String message, String userName, String role) async {
    return _localChatbot(message, userName);
  }

  static Future<String> getOfficerSuggestion(String issue, String dept, String level) async {
    return _localSuggestion(dept, level);
  }

  static String _localChatbot(String msg, String name) {
    final lower = msg.toLowerCase().trim();

    // Greetings - check first
    if (lower == 'hello' || lower == 'hi' || lower == 'hey' || lower == 'helo' ||
        lower.contains('namaskar') || lower.contains('namaste') || lower.contains('hii') ||
        lower == 'hlo' || lower == 'hlw') {
      return 'Namaskar $name ji! 🙏\n\nMain CivicEye AI Assistant hoon. Aap mujhse pooch sakte hain:\n• Complaint kaise file karein\n• Road, paani, bijli ki problems\n• Corruption report karna\n\nKya madad chahiye aaj? 😊';
    }

    // Complaint filing
    if (lower.contains('complaint') || lower.contains('file') || lower.contains('darj') || lower.contains('report')) {
      return 'Complaint file karna bahut aasaan hai! 📝\n\n1️⃣ Dashboard pe jaao\n2️⃣ Cases tab pe 🤖 button dabao\n3️⃣ Address aur problem likho\n4️⃣ AI automatically dept + urgency set kar dega!\n\nBas 30 second mein complaint file ho jaati hai! 🚀';
    }

    // Status tracking
    if (lower.contains('status') || lower.contains('track') || lower.contains('update') || lower.contains('kahan')) {
      return 'Apni complaint track karne ke liye:\n\n📋 Cases tab → apni complaint dhundho\n🔍 Complaint ID se filter karo\n\nStatus automatically update hota hai jab officer action leta hai! ✅';
    }

    // Road
    if (lower.contains('road') || lower.contains('sadak') || lower.contains('pothole') || lower.contains('gadd')) {
      return '🛣️ Sadak ki problem!\n\nPWD (Public Works Department) handle karta hai. SLA: 5 din.\n\nComplaint file karo → Cases tab → + button. Officer 24 ghante mein assign ho jaata hai!';
    }

    // Water
    if (lower.contains('water') || lower.contains('paani') || lower.contains('nal') || lower.contains('pipe')) {
      return '💧 Paani ki problem urgent hai!\n\nWater Department ka SLA sirf 3 din ka hai.\nAbhi complaint file karo — zyada wait mat karo!';
    }

    // Electricity
    if (lower.contains('bijli') || lower.contains('light') || lower.contains('electricity') || lower.contains('current') || lower.contains('power')) {
      return '⚡ Bijli problem!\n\nElectricity Board 2 din mein resolve karta hai.\nComplaint file karo → AI automatically Bijli dept ko assign kar dega!';
    }

    // Corruption
    if (lower.contains('corrupt') || lower.contains('bribe') || lower.contains('rishwat') || lower.contains('paisa')) {
      return '⚠️ Yeh bahut serious matter hai!\n\nCorruption complaint directly Anti-Corruption Cell ko jaati hai. SLA: 1 din.\n\nEvidence safe rakho (photo/video) aur TURANT complaint file karo! Hum protect karenge. 🛡️';
    }

    // Garbage
    if (lower.contains('garbage') || lower.contains('kachra') || lower.contains('safai') || lower.contains('waste')) {
      return '🗑️ Safai ki problem!\n\nSanitation Department 3 din mein resolve karta hai.\nComplaint file karo aur area ka photo attach karo for faster resolution!';
    }

    // Health
    if (lower.contains('health') || lower.contains('hospital') || lower.contains('doctor') || lower.contains('dawai')) {
      return '🏥 Health facility problem!\n\nHealth Department ko 2 din ka SLA hai. Agar emergency hai toh 108 call karo.\nComplaint file karo for systematic resolution!';
    }

    // Thanks
    if (lower.contains('thanks') || lower.contains('shukriya') || lower.contains('dhanyawad') || lower.contains('ok') || lower.contains('theek')) {
      return 'Khushi hui madad karke! 😊\n\nKoi aur problem ho toh bataiye. CivicEye hamesha aapke saath hai! 🏛️';
    }

    return 'Samajh gaya $name ji! 🤔\n\nAap Cases tab se apni problem file kar sakte hain — AI automatically sahi department ko assign karega.\n\nKoi specific problem hai? Road, paani, bijli, corruption? Batao main guide karunga! 😊';
  }

  static String _localSuggestion(String dept, String level) {
    if (level == 'Critical') return '🚨 URGENT: Abhi senior officer ko alert karein. 24 ghante mein site visit mandatory hai. Commissioner ko escalate karein agar 6 ghante mein action nahi.';
    if (dept == 'Water') return '1. Water supply team ko immediately dispatch karein\n2. Affected area mein tanker bhejein\n3. 48 ghante mein permanent fix karein';
    if (dept == 'Road') return '1. PWD team ko site inspection ke liye bhejein\n2. Temporary barricade lagaein safety ke liye\n3. 5 din mein repair complete karein';
    return '1. Complaint concerned department ko assign karein\n2. 24 ghante mein site inspection karein\n3. Citizen ko SMS update bhejein';
  }

  static String chatbotReplySync(String msg, String name, String role, bool isHindi) {
    final lower = msg.toLowerCase().trim();
    if (isHindi) {
      if (lower == 'hello' || lower == 'hi' || lower.contains('namaskar') || lower.contains('namaste') || lower.contains('नमस्ते')) {
        return 'नमस्कार $name जी! 🙏\n\nमैं CivicEye AI हूँ। आप पूछ सकते हैं:\n• शिकायत कैसे दर्ज करें\n• केस स्टेटस\n• कोई भी नागरिक समस्या';
      }
      if (lower.contains('शिकायत') || lower.contains('complaint') || lower.contains('file')) {
        return 'शिकायत दर्ज करना बहुत आसान है! 📝\n\n1️⃣ Cases tab → + बटन\n2️⃣ पता और समस्या लिखें\n3️⃣ AI अपने आप विभाग तय करेगा!\n\nबस 30 सेकंड! 🚀';
      }
      if (lower.contains('पानी') || lower.contains('paani') || lower.contains('water')) {
        return '💧 पानी की समस्या!\n\nजल विभाग का SLA 3 दिन। Cases → + से शिकायत करें।';
      }
      if (lower.contains('सड़क') || lower.contains('road') || lower.contains('sadak')) {
        return '🛣️ सड़क की समस्या!\n\nPWD 5 दिन में ठीक करेगा। Cases → + से शिकायत करें।';
      }
      if (lower.contains('बिजली') || lower.contains('bijli') || lower.contains('light')) {
        return '⚡ बिजली समस्या!\n\nविद्युत विभाग 2 दिन में। Cases → + से शिकायत करें।';
      }
      if (lower.contains('रिश्वत') || lower.contains('corrupt') || lower.contains('bribe')) {
        return '⚠️ गंभीर मामला! Anti-Corruption Cell को जाएगी। सबूत रखें और तुरंत शिकायत करें! 🛡️';
      }
      if (lower.contains('status') || lower.contains('स्टेटस') || lower.contains('track')) {
        return '📋 Cases tab → अपनी शिकायत खोजें। Officer action लेते ही update मिलेगा! ✅';
      }
      return 'समझ गया! 😊 Cases tab से शिकायत दर्ज करें — AI सही विभाग को assign करेगा।';
    }
    // Hinglish
    if (lower == 'hello' || lower == 'hi' || lower == 'hey' || lower == 'hii' || lower == 'hlo' || lower.contains('namaskar')) {
      return 'Namaskar $name ji! 🙏\n\nMain CivicEye AI hoon. Aap pooch sakte hain:\n• Complaint file karna\n• Status check karna\n• Koi bhi civic problem';
    }
    if (lower.contains('complaint') || lower.contains('file') || lower.contains('darj') || lower.contains('shikayat')) {
      return 'Complaint file karna bahut aasaan! 📝\n\n1️⃣ Cases tab → + button\n2️⃣ Address aur problem likho\n3️⃣ AI auto dept assign karega!\n\n30 second mein done! 🚀';
    }
    if (lower.contains('status') || lower.contains('track') || lower.contains('update')) {
      return '📋 Cases tab mein jaao → apni complaint dhundho.\n\nOfficer action lete hi status update hoga! ✅';
    }
    if (lower.contains('road') || lower.contains('sadak') || lower.contains('pothole')) {
      return '🛣️ Sadak ki problem!\n\nPWD 5 din mein fix karta hai. Cases → + se complaint karo!';
    }
    if (lower.contains('water') || lower.contains('paani') || lower.contains('nal')) {
      return '💧 Paani problem urgent hai!\n\nWater Dept SLA: 3 din. Abhi complaint file karo!';
    }
    if (lower.contains('bijli') || lower.contains('light') || lower.contains('electricity')) {
      return '⚡ Bijli problem!\n\nElectricity Board 2 din mein. Cases → + se complaint karo!';
    }
    if (lower.contains('garbage') || lower.contains('kachra') || lower.contains('safai')) {
      return '🗑️ Safai problem!\n\nSanitation Dept 3 din mein handle karta hai. Complaint karo!';
    }
    if (lower.contains('corrupt') || lower.contains('bribe') || lower.contains('rishwat')) {
      return '⚠️ Bahut serious hai!\n\nCorruption complaint Anti-Corruption Cell ko jaati hai. SLA: 1 din.\nEvidence rakho aur TURANT file karo! 🛡️';
    }
    if (lower.contains('thanks') || lower.contains('shukriya') || lower.contains('ok') || lower.contains('theek')) {
      return 'Khushi hui madad karke! 😊 Koi aur problem ho toh bataiye!';
    }
    return 'Samajh gaya $name ji! 😊\n\nCases tab se complaint file karo — AI sahi dept assign karega. Koi specific problem? Road/paani/bijli? Batao!';
  }

  static Map<String, dynamic> _localFallback(String issue) {
    final lower = issue.toLowerCase();
    String dept = 'Admin';
    String level = 'Medium';
    int score = 55;
    bool corrupt = false;
    int sla = 7;

    if (lower.contains('road') || lower.contains('sadak') || lower.contains('pothole') || lower.contains('gadd') || lower.contains('speed')) {
      dept = 'Road'; level = 'High'; score = 70; sla = 5;
    } else if (lower.contains('water') || lower.contains('paani') || lower.contains('pipe') || lower.contains('nal') || lower.contains('leakage')) {
      dept = 'Water'; level = 'High'; score = 75; sla = 3;
    } else if (lower.contains('bijli') || lower.contains('light') || lower.contains('electricity') || lower.contains('current') || lower.contains('power')) {
      dept = 'Bijli'; level = 'High'; score = 72; sla = 2;
    } else if (lower.contains('garbage') || lower.contains('kachra') || lower.contains('safai') || lower.contains('cleaning') || lower.contains('waste')) {
      dept = 'Sanitation'; level = 'Medium'; score = 60; sla = 3;
    } else if (lower.contains('bribe') || lower.contains('rishwat') || lower.contains('corrupt') || lower.contains('paisa mang') || lower.contains('demand')) {
      dept = 'Corruption'; level = 'Critical'; score = 95; corrupt = true; sla = 1;
    } else if (lower.contains('hospital') || lower.contains('health') || lower.contains('doctor') || lower.contains('dawai') || lower.contains('medicine')) {
      dept = 'Health'; level = 'High'; score = 80; sla = 2;
    } else if (lower.contains('crime') || lower.contains('theft') || lower.contains('chori') || lower.contains('safety') || lower.contains('accident')) {
      dept = 'Safety'; level = 'Critical'; score = 90; sla = 1;
    } else if (lower.contains('drain') || lower.contains('nali') || lower.contains('sewer') || lower.contains('flood') || lower.contains('baadh')) {
      dept = 'Sanitation'; level = 'High'; score = 78; sla = 3;
    }

    return {
      'dept': dept,
      'level': level,
      'score': score,
      'summary': '$dept department mein citizen ne complaint file ki hai. Turant dhyan dene ki zaroorat hai.',
      'action': 'Concerned department ko assign karein aur $sla din mein resolve karein.',
      'corrupt': corrupt,
      'sla_days': sla,
    };
  }
}
