class_name DuelData
## Bộ câu cho màn ĐỐI ĐÁP khi Quỳnh bị quan tóm.
## Quan đọc vế đầu (tục ngữ, ca dao, câu đối dân gian), Quỳnh chọn vế sau.
## Đúng: quan cứng họng phải tha, còn tức thêm (rage). Sai / hết giờ: mất một mạng.
##
## Thêm câu mới: thêm một dòng vào QUESTIONS.
##   q      — vế quan đọc
##   a      — vế đúng
##   wrong  — hai vế sai (càng hài càng tốt)
##   rage   — quan tức thêm bao nhiêu % khi bị đối lại
##   quan   — câu quan nói sau khi bị đối trúng

const QUESTIONS := [
	{"q": "Gần mực thì đen", "a": "gần đèn thì rạng", "wrong": ["gần quan thì đói", "gần bếp thì no"], "rage": 5,
		"quan": "Hừ... được, ta tha lần này!"},
	{"q": "Có công mài sắt", "a": "có ngày nên kim", "wrong": ["có ngày mỏi tay", "có ngày nên dao"], "rage": 5,
		"quan": "Hừm, thằng này cũng có học..."},
	{"q": "Một con ngựa đau", "a": "cả tàu bỏ cỏ", "wrong": ["cả làng đi xem", "cả tàu ăn thêm"], "rage": 5,
		"quan": "Ờ... ờ... đi đi!"},
	{"q": "Ăn cây nào", "a": "rào cây ấy", "wrong": ["trèo cây ấy", "chặt cây ấy"], "rage": 5,
		"quan": "Lần sau chưa chắc đã may thế đâu!"},
	{"q": "Đi một ngày đàng", "a": "học một sàng khôn", "wrong": ["mỏi cả đôi chân", "tốn một quan tiền"], "rage": 5,
		"quan": "Khôn quá hoá dại đấy con ạ!"},
	{"q": "Nước chảy", "a": "đá mòn", "wrong": ["bèo trôi", "cá bơi"], "rage": 4,
		"quan": "Dễ quá, ta đố lại câu khác sau!"},
	{"q": "Tốt gỗ hơn", "a": "tốt nước sơn", "wrong": ["tốt mái tranh", "tốt hũ tương"], "rage": 5,
		"quan": "Hừ! Áo ta sơn son thếp vàng đấy!"},
	{"q": "Học thầy không tày", "a": "học bạn", "wrong": ["học chơi", "đi chợ"], "rage": 5,
		"quan": "Bạn bè mày toàn lũ phá làng!"},
	{"q": "Thương người như thể", "a": "thương thân", "wrong": ["thương quan", "thương tiền"], "rage": 4,
		"quan": "Thôi được, ta... thương mày lần này."},
	{"q": "Ăn cỗ đi trước", "a": "lội nước theo sau", "wrong": ["rửa bát đi sau", "về nhà đi sau"], "rage": 9,
		"quan": "Mày... mày dám nói xỏ ta à?!"},
	{"q": "Tiền vào nhà khó", "a": "như gió vào nhà trống", "wrong": ["như quan vào nhà dân", "như nước vào ruộng cạn"], "rage": 6,
		"quan": "Nhà ta đầy tiền... à không, ý ta là..."},
	{"q": "Quan thấy kiện", "a": "như kiến thấy mỡ", "wrong": ["như mèo thấy chuột", "như dân thấy hội"], "rage": 12,
		"quan": "Láo! Láo quá! Nhưng... ta đã hứa tha..."},
	{"q": "Cướp đêm là giặc", "a": "cướp ngày là quan", "wrong": ["cướp ngày là trộm", "cướp chiều là mèo"], "rage": 14,
		"quan": "Thằng ranh!!! Ta... ta tức chết mất!"},
	{"q": "Miệng kẻ sang có gang có thép", "a": "đồ nhà khó vừa nhọ vừa thâm", "wrong": ["miệng kẻ khó có cháo có cơm", "đồ nhà giàu vừa thơm vừa ngọt"], "rage": 8,
		"quan": "Ta là kẻ sang, ta nói gì chả đúng!"},
	{"q": "Trời sinh ông Tú Cát", "a": "đất nứt con bọ hung", "wrong": ["đất sinh bà Tú Cát", "trăng soi ông Tú Cát"], "rage": 8,
		"quan": "Ta đâu phải Tú Cát! Mà... thôi đi đi!"},
	{"q": "Lợn cấn ăn cám tốn", "a": "chó khôn chớ cắn càn", "wrong": ["gà ngon ăn thóc nhiều", "mèo lười nằm bếp ấm"], "rage": 8,
		"quan": "Mày bảo ai là chó hả?!"},
]
