extends RefCounted
## Dialog Dukuh Wates. Setiap baris memuat tokoh, ekspresi, dan teks.
const PATIENTS := {"patient_1":"05", "patient_2":"02", "patient_3":"04", "patient_4":"09"}
const JAKA_PARTIAL := {
	"demam_panas": "Pikiranku sudah jernih, tetapi tubuhku masih terasa terbakar.",
	"racun_darah": "Aku sudah dapat berpikir dengan baik. Namun, rasa seperti bisa ini masih menjalar di tubuhku.",
	"igau_resah": "Tubuhku sudah lebih ringan… tetapi mengapa suara itu masih memanggilku?",
	"demam_panas+racun_darah": "Suara itu telah menghilang, tetapi panas dan rasa terbakar di dalam tubuhku masih menyiksa.",
	"demam_panas+igau_resah": "Rasa seperti bisa itu sudah reda. Namun, tubuhku masih panas… dan aku masih mendengar bisikan itu.",
	"racun_darah+igau_resah": "Panas tubuhku telah turun, tetapi rasa sakit dan bayangan itu masih menghantuiku.",
}

const SCENES := {
	"01": [
		["bahula","waspada","Jadi, inilah Dukuh Wates…"],
		["bahula","waspada","Aneh. Matahari sudah setinggi ini, tetapi jalanan begitu lengang. Bahkan tak terdengar suara anak-anak bermain."],
		["wira","prihatin","Lihatlah rumah-rumah itu, Bahula. Hampir semuanya tertutup rapat."],
		["wira","serius","Agaknya kabar mengenai wabah ini memang benar adanya."],
		["bahula","serius","Jika demikian, dari mana kita hendak memulai?"],
		["wira","prihatin","Kau dengar itu? Suara batuk dari rumah di depan sana."],
		["bahula","normal","Pergilah memeriksanya. Aku akan menyertaimu."],
		["wira","normal","Bekal herbal yang kubawa memang tak seberapa. Semoga cukup untuk pertolongan pertama."],
		["bahula","normal","Bila persediaanmu menipis, biarlah aku yang mencarinya di hutan. Kau dapat memusatkan perhatianmu kepada warga."],
		["wira","ramah","Baiklah, sahabatku. Mari kita mulai."],
	],
	"02A": [
		["patient_2","sakit","Uhuk… uhuk… Siapakah gerangan yang datang?"],
		["wira","ramah","Namaku Wira, Mbok. Aku seorang tabib.\nKudengar banyak warga di dukuh ini jatuh sakit."],
		["patient_2","sakit","Syukurlah… Sudah beberapa malam aku tak dapat tidur.\n[color=#efcd8b]Batuk ini[/color] tak kunjung reda, dan dadaku terasa begitu [color=#efcd8b]sesak[/color]."],
		["wira","prihatin","Lenganmu itu, Mbok. Mengapa kau membalutnya dengan kain?"],
		["patient_2","cemas","Mulanya hanya [color=#efcd8b]luka kecil[/color] ketika memetik sirih.\nKini kulit di sekitarnya memerah, bahkan mulai [color=#efcd8b]bernanah[/color]."],
		["wira","serius","Tenanglah. Izinkan aku memeriksamu terlebih dahulu."],
	],
	"02B": [
		["patient_2","cemas","Bagaimana, Ki Tabib? Adakah yang dapat meringankan sakitku?"],
		["wira","ramah","Ada, Mbok. Bersabarlah sebentar selagi aku menyiapkan ramuannya."],
	],
	"02C": [
		["wira","ramah","Mbok Sari, aku telah menyiapkan ramuan untukmu."],
		["patient_2","penuh_harap","Semoga kali ini aku dapat bernapas dengan lega."],
	],
	"02D": [
		["patient_2","lega","Ah… betapa ringannya dada ini! Sudah lama aku tak dapat menarik napas sedalam ini."],
		["patient_2","bahagia","Perih di lenganku pun telah reda. Terima kasih, Ki Tabib."],
		["wira","bahagia","Syukurlah. Jangan dahulu kembali bekerja sebelum tenagamu benar-benar pulih."],
	],
	"02E": [
		["patient_2","lega","Batukku telah mereda, dan luka ini tak lagi terasa perih."],
		["patient_2","bahagia","Semoga kebaikanmu mendapat balasan dari para dewata, Ki Tabib."],
		["wira","ramah","Jagalah kesehatanmu, Mbok."],
	],
	"02F": [
		["patient_2","kesakitan","Lukaku sudah membaik, tetapi… uhuk… dadaku masih terasa [color=#efcd8b]sesak[/color]."],
		["wira","prihatin","Aku mengerti. Masih ada keluhan pada pernapasanmu yang harus kutangani."],
		["patient_2","cemas","Aku sudah dapat bernapas lebih lega. Hanya saja, lenganku masih terasa perih."],
		["wira","serius","Baiklah. Kini aku akan memusatkan perhatianku pada lukamu."],
	],
	"02G": [
		["patient_2","cemas","Maafkan aku, Ki Tabib. Sepertinya sakit ini belum juga mereda."],
		["wira","menyesal","Tiada yang perlu kau sesali, Mbok. Biarlah kutelaah kembali racikan tadi."],
	],
	"02H": [
		["patient_2","bahagia","Pagi ini aku sudah dapat memetik sirih kembali. Semua berkat pertolonganmu."],
		["patient_2","bahagia","Sudah lama aku tak merasakan udara pagi sesegar ini."],
		["patient_2","lega","Masih banyak warga yang membutuhkanmu, Ki Tabib. Semoga perjalananmu diberkahi."],
	],
	"03": [
		["bahula","tersenyum","Rupanya ilmu usadamu masih dapat diandalkan, Wira."],
		["wira","serius","Jangan lekas berpuas hati. Aku belum mengetahui apa yang menyebabkan mereka jatuh sakit."],
		["bahula","normal","Setidaknya kini kita tahu bahwa penyakit ini masih dapat disembuhkan."],
		["wira","ramah","Benar. Mari kita periksa warga lainnya sebelum keadaan mereka memburuk."],
	],
	"04A": [
		["patient_3","menggigil","Dingin… Mengapa udara hari ini begitu dingin?"],
		["wira","prihatin","Matahari sedang terik, Nyi. Sejak kapan tubuhmu [color=#efcd8b]menggigil[/color] seperti ini?"],
		["patient_3","menggigil","Sejak dua malam yang lalu. Aku telah menyelimuti tubuhku dengan berlapis-lapis kain, tetapi dinginnya seperti menusuk hingga ke tulang."],
		["wira","normal","Apakah engkau masih dapat berjalan seperti biasa?"],
		["patient_3","menggigil","Lutut dan pergelangan tanganku [color=#efcd8b]membengkak[/color]. Bahkan untuk menggenggam gayung pun rasanya sakit sekali."],
		["wira","serius","Jangan paksakan tubuhmu bergerak. Biarkan aku memeriksanya."],
	],
	"04B": [
		["patient_3","menggigil","Ki Tabib… tubuhku masih [color=#efcd8b]menggigil[/color]."],
		["wira","ramah","Aku sedang menyiapkan sesuatu untuk membantumu, Nyi."],
	],
	"04C": [
		["wira","ramah","Nyi Warni, ramuanmu telah siap."],
		["patient_3","penuh_harap","Mudah-mudahan aku dapat kembali berdiri tanpa rasa sakit."],
	],
	"04D": [
		["patient_3","lega","Hangat… akhirnya tubuhku kembali terasa hangat."],
		["patient_3","lega","Lihatlah, Ki Tabib! Aku bahkan dapat menggerakkan tanganku tanpa kesakitan."],
		["wira","bahagia","Syukurlah. Kini engkau dapat beristirahat dengan lebih tenang."],
	],
	"04E": [
		["patient_3","lega","Tubuhku tak lagi [color=#efcd8b]menggigil[/color]. Bengkak pada persendianku pun mulai mereda."],
		["patient_3","lega","Terima kasih telah menolongku, Ki Tabib."],
	],
	"04F": [
		["patient_3","menggigil","Sendiku sudah terasa lebih ringan, tetapi dingin ini belum juga pergi."],
		["wira","prihatin","Aku masih perlu mencari ramuan yang dapat menghangatkan tubuhmu."],
		["patient_3","penuh_harap","Tubuhku sudah terasa hangat, tetapi lututku masih sakit ketika digerakkan."],
		["wira","serius","Jangan dahulu berdiri, Nyi. Masih ada radang yang perlu kutangani."],
	],
	"04G": [
		["patient_3","menggigil","Aku masih [color=#efcd8b]menggigil[/color], Ki Tabib… dan persendianku masih terasa nyeri."],
		["wira","menyesal","Rupanya racikan ini belum tepat. Aku akan mencobanya kembali."],
	],
	"04H": [
		["patient_3","lega","Kini aku dapat kembali menenun tanpa rasa sakit."],
		["patient_3","lega","Hangatnya sinar matahari ternyata begitu menyenangkan."],
		["patient_3","lega","Semoga warga lainnya segera pulih seperti diriku."],
	],
	"05A": [
		["patient_1","lemah","Aduh… padahal masih banyak pekerjaan yang belum kuselesaikan."],
		["wira","prihatin","Pekerjaan dapat menunggu, Pak. Wajahmu tampak pucat sekali."],
		["patient_1","lemah","Tubuhku panas seperti dipanggang di atas bara. Sejak semalam aku hanya dapat berbaring."],
		["wira","normal","Sudahkah kau makan sesuatu pagi ini?"],
		["patient_1","lemah","Baru mencium bau nasi saja [color=#efcd8b]perutku[/color] sudah bergejolak. Apa pun yang kutelan rasanya hendak keluar kembali."],
		["wira","serius","Baiklah. Mari kuperiksa keadaanmu."],
	],
	"05B": [
		["patient_1","lemah","Bagaimana, Ki Tabib? Masih adakah harapan bagiku untuk kembali bekerja?"],
		["wira","ramah","Tentu saja. Namun, bersabarlah dahulu."],
	],
	"05C": [
		["wira","ramah","Pak Kartono, aku telah membawa ramuan untukmu."],
		["patient_1","lemah","Asalkan perut ini kembali tenang, sepahit apa pun akan kuterima."],
	],
	"05D": [
		["patient_1","lega","Wah! Panas di tubuhku telah sirna. [color=#efcd8b]Perutku[/color] pun tak lagi bergejolak."],
		["patient_1","lega","Bahkan sekarang aku mulai memikirkan sepiring nasi hangat."],
		["wira","bahagia","Kalau begitu, agaknya selera makanmu telah kembali."],
	],
	"05E": [
		["patient_1","lega","Syukurlah… tubuhku sudah jauh lebih ringan. Mualku pun telah reda."],
		["wira","ramah","Beristirahatlah dahulu sebelum kembali ke ladang."],
	],
	"05F": [
		["patient_1","lemah","[color=#efcd8b]Perutku[/color] sudah tenang, tetapi tubuhku masih terasa panas."],
		["wira","serius","Demammu belum reda. Aku akan menyiapkan ramuan lainnya."],
		["patient_1","lemah","Panas tubuhku sudah turun, tetapi perut ini masih terasa melilit."],
		["wira","prihatin","Aku mengerti. Masih ada gangguan pada perutmu yang perlu kutangani."],
	],
	"05G": [
		["patient_1","lemah","Aduh… tampaknya aku masih harus berbaring lebih lama lagi."],
		["wira","menyesal","Bersabarlah. Aku perlu memeriksa kembali bahan-bahan yang kugunakan."],
	],
	"05H": [
		["patient_1","serius","Tunggu sebentar, Ki Tabib. Ada sesuatu yang barangkali perlu kauketahui."],
		["wira","normal","Apakah itu?"],
		["patient_1","serius","Tiga malam yang lalu, ketika pulang dari ladang, aku melihat [color=#efcd8b]kabut tebal[/color] merayap dari arah utara."],
		["patient_1","serius","Mulanya kukira kabut biasa. Namun, rerumputan yang dilewatinya menghitam sebelum fajar tiba."],
		["wira","berpikir","Dan setelah malam itu, warga mulai jatuh sakit?"],
		["patient_1","serius","Benar. Mula-mula hanya seorang, lalu semakin banyak hingga seluruh dukuh menjadi seperti sekarang."],
		["wira","serius","Terima kasih, Pak. Keteranganmu sangat berarti bagi kami."],
	],
	"05I": [
		["patient_1","lega","Hari ini aku sudah dapat menikmati nasi tanpa merasa mual."],
		["patient_1","lega","Ladangku pasti sudah dipenuhi rumput liar. Sudah waktunya aku kembali bekerja."],
		["patient_1","serius","Berhati-hatilah apabila hendak menuju utara, Ki Tabib."],
	],
	"06A": [
		["wira","berpikir","Hmm… persediaan yang kubawa tak lagi mencukupi."],
		["bahula","normal","Bukankah tadi sudah kukatakan? Serahkan urusan mencari tumbuhan kepadaku."],
		["wira","normal","Beberapa tumbuhan masih dapat ditemukan di [color=#efcd8b]pekarangan desa[/color]. Namun, sebagian lainnya hanya tumbuh di luar pagar dukuh."],
		["bahula","tersenyum","Kalau begitu, biarlah aku menyusuri hutan. Kau tetaplah di sini bersama para warga."],
		["wira","prihatin","Berhati-hatilah, Bahula. Kabut itu mungkin menyimpan bahaya yang belum kita ketahui."],
		["bahula","tersenyum","Tenang saja. Aku tak berniat pulang dengan tangan kosong."],
	],
	"06B": [
		["bahula","normal","Wira, biar aku memeriksa keadaan di sekitar dukuh. Barangkali ada tumbuhan yang dapat kaupergunakan."],
		["wira","ramah","Baiklah. Jangan mengambil risiko yang tak perlu."],
	],
	"07A": [
		["bahula","waspada","Kabut ini terasa lebih pekat di luar pagar. Aku harus tetap waspada."],
	],
	"07B": [
		["bahula","normal","Tanahnya cukup lembap. Rimpang dan tumbuhan obat biasanya tumbuh subur di tempat seperti ini."],
	],
	"07C": [
		["bahula","tersenyum","Ini pasti berguna bagi Wira. Sebaiknya kusimpan dahulu."],
	],
	"07D": [
		["bahula","serius","Seekor babi hutan… Agaknya ia tak akan membiarkanku lewat begitu saja."],
	],
	"07E": [
		["bahula","waspada","Ular berbisa. Aku harus menjaga jarak dan menunggu saat yang tepat."],
	],
	"07F": [
		["bahula","serius","[color=#efcd8b]Kecubung[/color]… Wira pernah mengingatkanku tentang [color=#efcd8b]racun[/color] yang terkandung di dalamnya."],
	],
	"07G": [
		["bahula","curiga","Reruntuhan di tengah hutan… Sudah berapa lama tempat ini ditinggalkan?"],
		["bahula","curiga","Aneh. Ada jejak kaki yang masih baru di antara bebatuan ini."],
	],
	"07H": [
		["bahula","tersenyum","Wira, lihatlah apa yang kutemukan di hutan."],
		["wira","bahagia","Bagus sekali, Bahula. Dengan persediaan ini, aku dapat menyiapkan lebih banyak ramuan."],
		["bahula","normal","Hutan itu dipenuhi hewan liar. Jika kau memerlukan bahan lainnya, katakan saja kepadaku."],
		["wira","ramah","Terima kasih, sahabatku."],
	],
	"08A": [
		["patient_2","sakit","Anak muda… apakah engkau datang bersama sang tabib?"],
		["bahula","normal","Benar, Mbok. Beristirahatlah dahulu. Akan kusampaikan keadaanmu kepadanya."],
	],
	"08B": [
		["patient_3","menggigil","Tolong… apakah kau mengetahui sesuatu yang dapat menghilangkan rasa dingin ini?"],
		["bahula","normal","Sahabatku seorang tabib. Ia lebih memahami perkara semacam ini."],
	],
	"08C": [
		["patient_1","lemah","Kau membawa keris. Apakah kau seorang prajurit?"],
		["bahula","tersenyum","Aku hanya seorang pengembara yang menyertai sahabatku. Dialah tabib yang dapat menolongmu."],
	],
	"08D": [
		["patient_4","ketakutan","Jangan… jangan pergi ke sana…"],
		["bahula","waspada","Tenanglah, Kawan. Aku akan meminta Wira memeriksa keadaanmu."],
	],
	"09A": [
		["patient_4","ketakutan","Jangan mendekat… Aku tak ingin mendengarnya lagi!"],
		["wira","ramah","Tenanglah. Namaku Wira. Aku datang untuk menolongmu."],
		["patient_4","ketakutan","Panas… seluruh tubuhku terasa terbakar. Tetapi di dalam dada ini, ada sesuatu yang terasa seperti bisa menjalar."],
		["wira","prihatin","Cobalah menatapku. Apakah engkau masih dapat mendengar suaraku?"],
		["patient_4","ketakutan","Setiap kali kupejamkan mata, aku kembali melihatnya. [color=#efcd8b]Bayangan[/color] itu… dan suara perempuan yang terus memanggil namaku."],
		["wira","serius","Demamnya tinggi, kesadarannya pun terganggu. Aku harus memeriksanya dengan saksama."],
	],
	"09B": [
		["patient_4","ketakutan","Suara itu… ia masih ada di dalam kepalaku…"],
		["wira","prihatin","Tetaplah bersamaku, Jaka. Aku akan segera kembali."],
	],
	"09C": [
		["wira","ramah","Jaka, dengarkan suaraku. Aku telah menyiapkan ramuan untukmu."],
		["patient_4","ketakutan","Tolong… hentikan semua ini…"],
	],
	"09D": [
		["patient_4","lega","Di mana… aku?"],
		["wira","normal","Kau berada di Dukuh Wates. Bagaimana keadaanmu sekarang?"],
		["patient_4","lega","Panas itu telah hilang. Tubuhku pun tak lagi terasa seperti dialiri bisa."],
		["patient_4","lega","Dan suara itu… akhirnya aku tak mendengarnya lagi."],
	],
	"09E": [
		["patient_4","lega","Kepalaku terasa lebih jernih. Aku dapat mengingat kembali apa yang terjadi."],
		["wira","ramah","Syukurlah, Jaka. Kau telah melewati masa sulit."],
	],
	"09F": [
		["wira","prihatin","Sebagian pengaruh penyakit ini telah mereda. Aku harus menuntaskan sisanya sebelum keadaanmu kembali memburuk."],
	],
	"09G": [
		["patient_4","ketakutan","Tidak… jangan panggil aku lagi! Pergilah!"],
		["wira","menyesal","Racikan ini belum mampu memulihkannya. Aku harus menemukan perpaduan yang lebih tepat."],
	],
	"09H": [
		["patient_4","serius","[color=#efcd8b]Ki Tabib… aku ingat sekarang[/color]. Semuanya bermula ketika aku pergi mencari kayu bakar."],
		["wira","normal","Di mana kau mencari kayu kala itu?"],
		["patient_4","serius","Di hutan, jauh di sebelah utara dukuh. Hari mulai gelap ketika kudengar suara perempuan melantunkan [color=#efcd8b]kidung[/color]."],
		["patient_4","serius","Aku mengikuti suara itu hingga tiba di jalan menuju [color=#efcd8b]rumpun bambu[/color]. Di sanalah kulihat beberapa [color=#efcd8b]bayangan[/color] bergerak di balik kabut."],
		["wira","berpikir","[color=#efcd8b]Bayangan[/color] manusia?"],
		["patient_4","serius","Entahlah. Mereka bergerak mengelilingi sesuatu. Aku tak berani mendekat."],
		["patient_4","serius","Ketika hendak berbalik, salah satu dari mereka menoleh ke arahku. Sejak itulah aku tak ingat apa-apa lagi."],
		["wira","serius","Apakah kau masih mengingat jalan menuju tempat itu?"],
		["patient_4","serius","Lewatilah [color=#efcd8b]Gerbang Utara[/color]. Ikuti jalan menuju [color=#efcd8b]hutan bambu[/color] dan [color=#efcd8b]Sendang Hulu[/color]. Tetapi kumohon, berhati-hatilah."],
		["wira","ramah","Terima kasih, Jaka. Kesaksianmu mungkin dapat menyelamatkan lebih banyak orang."],
	],
	"09I": [
		["patient_4","serius","Aku masih teringat malam itu, tetapi kini aku dapat tidur dengan tenang."],
		["patient_4","serius","Jika hendak menuju [color=#efcd8b]hutan bambu[/color], jangan biarkan kabut memisahkan kalian."],
		["patient_4","lega","Kelak, jika dukuh ini kembali tenteram, aku ingin melupakan semua yang kulihat malam itu."],
	],
	"10": [
		["bahula","serius","Kabut dari utara, [color=#efcd8b]kidung[/color] seorang perempuan, dan [color=#efcd8b]bayangan[/color] di tengah hutan…"],
		["wira","serius","Kesaksian mereka mengarah ke tempat yang sama."],
		["bahula","curiga","Kau menduga ada seseorang di balik wabah ini?"],
		["wira","berpikir","Aku belum berani menyimpulkannya. Namun, penyakit yang menimpa warga di sini memiliki beberapa kejanggalan."],
		["bahula","serius","Kalau begitu, kita harus menyelidiki hutan itu."],
		["wira","normal","Benar. Tetapi sebelum berangkat, kita harus memastikan seluruh warga di dukuh ini telah pulih."],
		["bahula","normal","Baiklah. Kita tuntaskan urusan di sini terlebih dahulu."],
	],
	"11": [
		["bahula","lega","Akhirnya… seluruh warga telah tertolong."],
		["wira","bahagia","Syukurlah kita tiba sebelum terlambat."],
		["bahula","normal","Lihatlah, Wira. Kabut yang menyelimuti gerbang mulai menipis."],
		["wira","serius","Agaknya wabah dan kabut itu memiliki hubungan yang lebih erat daripada dugaanku."],
		["bahula","normal","Jalan menuju utara kini telah terbuka. Bagaimana menurutmu?"],
		["wira","berpikir","Selama sumber wabah ini belum ditemukan, dukuh lain mungkin akan mengalami nasib yang sama."],
		["wira","serius","Kita harus melanjutkan perjalanan."],
		["bahula","tersenyum","Aku akan berjalan di depan. Mari kita lihat apa yang menanti di balik hutan itu."],
	],
	"12A": [
		["bahula","waspada","Kabut ini terlalu tebal. Bahkan jalan di balik gerbang tak lagi terlihat."],
		["bahula","serius","Sebaiknya kuselesaikan dahulu urusanku bersama Wira di dukuh."],
	],
	"12B": [
		["bahula","waspada","Jalan ini sepi sekali. Padahal menurut warga, dahulu banyak pedagang melintasinya."],
		["wira","normal","Sejak wabah melanda, tentu tak banyak orang yang berani melakukan perjalanan."],
		["bahula","terkejut","Tunggu… Kau mendengarnya, Wira?"],
		["wira","serius","Ya."],
		["bahula","curiga","Mungkinkah itu suara yang dimaksud Jaka?"],
		["wira","serius","Entahlah. Namun, kini aku yakin kita berada di jalan yang benar."],
		["bahula","serius","Kalau begitu, jangan sampai kita kehilangan jejaknya."],
	],
	"lost": [
		["wira","terpukul","Tidak… wabah ini telah menyebar terlalu jauh."],
		["bahula","serius","Wira, kita harus mundur. Kabut itu telah menyelimuti seluruh dukuh."],
		["wira","menyesal","Andai saja aku memiliki lebih banyak waktu…"],
	],
}
