const dbRaw = db.getSiblingDB('perso_raw');

// 1. Raw Telegram Messages
const rawMessages = [
  {
    telegram_chat_id: NumberLong("-1001234567890"),
    telegram_message_id: NumberLong(3401),
    chat_title: "بازار سراسری سلامت و تجهیزات پزشکی ایران",
    chat_type: "channel",
    sender_id: NumberLong(88880005),
    sender_username: "omid_salamat_teb",
    sender_display_name: "تجهیز گستر امید سلامت",
    message_text: "فروش فوری سرم نرمال سالین ۵۰۰ میلی‌لیتر داروپخش. کارتن ۲۴ عددی، قیمت هر بطری ۲۴,۵۰۰ تومان. تاریخ انقضا تا ۲۰۲۸. انبار پاستور تهران تحویل فوری. تماس و هماهنگی تلگرام.",
    message_date: new Date(Date.now() - 2 * 3600 * 1000),
    received_at: new Date(Date.now() - 2 * 3600 * 1000),
    processing_status: "processed"
  },
  {
    telegram_chat_id: NumberLong("-1001555444333"),
    telegram_message_id: NumberLong(2180),
    chat_title: "کانال تامین ملزومات و مصرفی بیمارستانی",
    chat_type: "channel",
    sender_id: NumberLong(88880001),
    sender_username: "daroupakhsh_official",
    sender_display_name: "شرکت پخش رازی و داروپخش",
    message_text: "پارت جدید دستکش معاینه نیتریل آبی اوپ-پرفکت حریر سایز مدیوم بدون پودر رسید. قیمت جعبه‌ای ۱۳۸,۰۰۰ تومان. سقف سفارش نامحدود، تحویل انبار ولیعصر تهران.",
    message_date: new Date(Date.now() - 3 * 3600 * 1000),
    received_at: new Date(Date.now() - 3 * 3600 * 1000),
    processing_status: "processed"
  },
  {
    telegram_chat_id: NumberLong("-1001777888999"),
    telegram_message_id: NumberLong(4810),
    chat_title: "بورس تجهیزات دیابت، مانیتورینگ و ارتوپدی",
    chat_type: "supergroup",
    sender_id: NumberLong(88880003),
    sender_username: "iran_med_distributor",
    sender_display_name: "تجهیزات پزشکی ایران‌مد",
    message_text: "تعداد ۶ عدد دستگاه فشارسنج دیجیتال بازویی امرن مدل M3 Comfort پلمپ شرکتی با کاف هوشمند و ۳ سال گارانتی معتبر پایکار بنیان طب موجود است. قیمت ۳,۲۹۰,۰۰۰ تومان تهران تقاطع جمهوری.",
    message_date: new Date(Date.now() - 1 * 3600 * 1000),
    received_at: new Date(Date.now() - 1 * 3600 * 1000),
    processing_status: "processed"
  },
  {
    telegram_chat_id: NumberLong("-1001777888999"),
    telegram_message_id: NumberLong(4805),
    chat_title: "بورس تجهیزات دیابت، مانیتورینگ و ارتوپدی",
    chat_type: "supergroup",
    sender_id: NumberLong(88880007),
    sender_username: "novin_teb_part",
    sender_display_name: "نوین طب پارت آریا",
    message_text: "توزیع نوار تست قند خون آکوچک اینستنت (بسته ۵۰ تایی) هولوگرام‌دار اصل با شناسه TTAC. قیمت هر بسته ۲۷۵,۰۰۰ تومان. حداقل سفارش ۵ بسته. تهران سعادت‌آباد.",
    message_date: new Date(Date.now() - 4 * 3600 * 1000),
    received_at: new Date(Date.now() - 4 * 3600 * 1000),
    processing_status: "processed"
  },
  {
    telegram_chat_id: NumberLong("-1001555444333"),
    telegram_message_id: NumberLong(2185),
    chat_title: "کانال تامین ملزومات و مصرفی بیمارستانی",
    chat_type: "channel",
    sender_id: NumberLong(88880008),
    sender_username: "tehran_sanitary_co",
    sender_display_name: "پخش سراسری بهداشت و درمان پایتخت",
    message_text: "فروش عمده سرنگ ۵ سی‌سی لوئرلاک آوا پزشک، کارتن ۸۰۰ عددی، کاملاً استریل گیج ۲۲، قیمت کارتن ۱,۷۲۰,۰۰۰ تومان. انبار خیابان انقلاب تهران.",
    message_date: new Date(Date.now() - 5 * 3600 * 1000),
    received_at: new Date(Date.now() - 5 * 3600 * 1000),
    processing_status: "processed"
  }
];

rawMessages.forEach(msg => {
  dbRaw.telegram_messages.updateOne(
    { telegram_chat_id: msg.telegram_chat_id, telegram_message_id: msg.telegram_message_id },
    { $set: msg },
    { upsert: true }
  );
});

// Clean up any null index documents if any
dbRaw.telegram_messages.deleteMany({ telegram_chat_id: null });

print("MongoDB telegram_messages updated count: " + dbRaw.telegram_messages.countDocuments());
