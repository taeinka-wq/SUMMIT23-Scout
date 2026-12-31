// 사이트 설정. Supabase 주소와 공개용 키는 이미 들어 있습니다.
window.SCOUT_CONFIG = {
  SUPABASE_URL: "https://pofhnwnqzkrdubkmdejx.supabase.co",
  SUPABASE_KEY: "sb_publishable_kdbA0bilKb2MbvKnBG0Psg_m85TTkGa",

  // 감독 로그인 방식
  //   "simple"     : 이름·학교·전화·이메일을 적으면 바로 들어옵니다. 메일 발송 설정이 필요 없습니다.
  //   "email-code" : 이메일로 인증번호를 보내고, 같은 이메일이면 항상 같은 계정으로 들어옵니다. 메일 발송 서비스(SMTP) 설정이 먼저 필요합니다.
  //   "email-link" : 적은 이메일로 로그인 링크를 보냅니다. 메일 발송 서비스(SMTP) 설정이 먼저 필요합니다.
  LOGIN_MODE: "email-code",

  // 감독이 누르는 문의 버튼의 연락처
  WHATSAPP: "821048565329",
  WHATSAPP_TEXT: "+82 10-4856-5329",
  EMAIL: "taeinka@summit-23.com"
};
