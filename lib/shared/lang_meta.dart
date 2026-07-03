// Shared language metadata — import this in any page that needs language info

class LangMeta {
  final String code, flag, native;
  const LangMeta(this.code, this.flag, this.native);
}

const kSupportedLangs = [
  LangMeta('fr', '🇫🇷', 'Français'),
  LangMeta('en', '🇬🇧', 'English'),
  // Add more here later: LangMeta('bm', '🇲🇱', 'Bamanankan'),
];