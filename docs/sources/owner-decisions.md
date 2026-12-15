# Owner decisions (recorded 2026-12-14, in the owner's words, paraphrased)

1. The app is non-commercial and non-profit.
2. The app name is "Muslim" for now.
3. Reciters wanted: Yasser Al-Dosari, Muhammad Refaat and the top reciters.
4. For permissions the owner cannot obtain: use free alternatives, or use the source and the owner will handle any rights holder's response. The app is to be treated as falling under "personal and educational" use.

## How the builder applies this
- Where a source's terms were read and allow the use (e.g. alquran.cloud audio for personal and educational use), it is used and the owner's classification is noted in the registry.
- The builder still does not scrape pages whose terms were unreadable or forbid it (sunnah.com, dorar.net, quran.com). An owner decision accepts the owner's own risk; it does not change what a third party's terms say.
- Every such case stays visible in the registry so the reviewers can see it.

## 2026-12-15: rights are the owner's risk, not a blocker
The owner said audio and hadith may be used regardless of licence. Applied as follows: items are included, but each record states plainly that its rights are NOT cleared (mp3quran-audio, hadith-api-dataset; the Azan in the app is CC0 and clean). A bundled item with uncleared redistribution needs a written `owner_override` in the registry (enforced by tool/validate_registry.dart), so reviewers see a decision, not an oversight. The builder still does not download files whose identity it cannot verify (for example an "adhan by Muhammad Refaat" from an unknown website), because a mislabelled religious recording is an accuracy problem, not a rights problem. Resolve all of these before any store release.
