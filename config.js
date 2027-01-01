// 사이트 설정. Supabase 주소와 공개용 키는 이미 들어 있습니다.
window.SCOUT_CONFIG = {
  SUPABASE_URL: "https://pofhnwnqzkrdubkmdejx.supabase.co",
  SUPABASE_KEY: "sb_publishable_kdbA0bilKb2MbvKnBG0Psg_m85TTkGa",

  // 감독 로그인 방식
  //   "simple"     : 이름·학교·전화·이메일을 적으면 바로 들어옵니다. 메일 발송 설정이 필요 없습니다.
  //   "email-code" : 이메일로 인증번호를 보내고, 같은 이메일이면 항상 같은 계정으로 들어옵니다. 메일 발송 서비스(SMTP) 설정이 먼저 필요합니다.
  //   "email-link" : 적은 이메일로 로그인 링크를 보냅니다. 메일 발송 서비스(SMTP) 설정이 먼저 필요합니다.
  LOGIN_MODE: "simple",

  // 감독이 누르는 문의 버튼의 연락처
  WHATSAPP: "821048565329",
  WHATSAPP_TEXT: "+82 10-4856-5329",
  EMAIL: "taeinka@summit-23.com",

  // 관리자 전용 "메일 업무" 탭 (구글 시트에서 바로 읽어 옵니다)
  //   GOOGLE_CLIENT_ID : Google Cloud에서 만든 OAuth 클라이언트 ID (공개되어도 되는 값)
  //   SHEET_ID         : "학교 리스트업 작업" 시트의 ID
  //   MAILER_URL       : Summit Mailer 주소
  //   STAFF            : 담당자 이메일 → 화면에 보여 줄 이름
  STAFF: {
    "taeinka@summit-23.com": "가태인",
    "hshong@summit-23.com": "홍현승",
    "slchung@summit-23.com": "정성룡",
    "kyu@summit-23.com": "배규상"
  },
  GOOGLE_CLIENT_ID: "471891466520-vtgukgduoera1t9bpn50p6c14thfh0uu.apps.googleusercontent.com",
  SHEET_ID: "1WFpIx2V6cRr0s8N0R88uLnW1jRInVXBOIgz8KV1Nf_8",
  // "상담 신청서(응답)" 시트의 ID (회사 전용 > 상담 신청)
  CONSULT_SHEET_ID: "18cOX1jbNI_hJYw0nlMM6WygK-4TYbjPaK-4cxiq_c2Q",
  MAILER_URL: "https://script.google.com/a/macros/summit-23.com/s/AKfycbw38DQiIbKrAEU8ssNdfNDi2PRKw1pQ4kgbcd7hUW_3k0VZxEXkf0SWsF8iPel5aJVpGg/exec"
};
