# LIFE BLOOD NETWORK

বাংলাদেশভিত্তিক স্বেচ্ছায় রক্তদাতা ও রক্তের আবেদন ব্যবস্থাপনার প্ল্যাটফর্ম।

## প্রযুক্তি
- Next.js 15, React 19, TypeScript, Tailwind CSS 4

## বর্তমান UI পেজ
- `/` — Homepage
- `/about` — পরিচিতি
- `/donors` — রক্তদাতা খোঁজার পরিকল্পিত বিভাগ
- `/request-blood` — রক্তের আবেদন
- `/request-board` — আবেদন বোর্ড
- `/branches` — জেলা ও উপজেলা শাখা
- `/ranking` — অবদান র‍্যাংকিং
- `/register` — সদস্য নিবন্ধন তথ্য
- `/member` — সদস্য ড্যাশবোর্ডের UI প্রিভিউ
- `/admin` — অ্যাডমিন ড্যাশবোর্ডের UI প্রিভিউ
- `/login` — সাইন-ইন UI প্রিভিউ

## লোকালি চালানো
```bash
npm install
npm run dev
```
তারপর http://localhost:3000 খুলুন। Production build: `npm run build`.

## গুরুত্বপূর্ণ সীমাবদ্ধতা
বর্তমানে authentication, database, donor search, blood-request submission, OTP, payment বা admin authorization চালু নেই। ড্যাশবোর্ডের তথ্য বাস্তব ডেটা নয়।

## নিরাপত্তা
- ব্যক্তিগত যোগাযোগ ও পরিচয়সংক্রান্ত তথ্য অনুমতি ছাড়া প্রকাশ করা হবে না।
- NID বা জন্মনিবন্ধনের তথ্য পাবলিক প্রোফাইল বা QR কোডে রাখা হবে না।
- রক্তদান সম্পন্ন হয়েছে বলে দেখানোর আগে যাচাই প্রয়োজন।
- বাস্তব ডেটা চালুর আগে authentication, authorization, rate limiting ও server-side validation যুক্ত করতে হবে।
- জরুরি চিকিৎসার ক্ষেত্রে হাসপাতাল ও চিকিৎসকের পরামর্শকে অগ্রাধিকার দিন।
