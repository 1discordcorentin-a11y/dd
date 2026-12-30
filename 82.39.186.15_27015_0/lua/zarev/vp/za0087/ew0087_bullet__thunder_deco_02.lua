-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_bullet__thunder_deco_02.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = (r4 * r4)
			r13 = (r2 * r2)
			r14 = (r5 * r5)
			r15 = fma(r6, r6, r12)
			r12 = fma(r7, r7, r13)
			r13 = A.RandomAttr[1]
			r16 = fma(r8, r8, r14)
			r14 = fma(r9, r9, r15)
			r15 = fma(r10, r10, r12)
			r12 = sqrt(r14)
			r17 = fma(r11, r11, r16)
			r16 = sqrt(r15)
			r18 = sqrt(r17)
			r19 = (r12 > 0.0)
			r12 = A.ScaleAttr[1]
			r20 = (r16 > 0.0)
			r16 = (r18 > 0.0)
			r21 = mn(0.0, r13)
			r22 = r14
			r23 = r18
			if r19 then
				r18 = rsq(r14)
				r22 = r18
			end
			if r20 then
				r18 = rsq(r15)
				r15 = r18
			else
				r15 = 0
			end
			r18 = r15
			if r16 then
				r15 = rsq(r17)
				r17 = r15
			else
				r17 = 0
			end
			r15 = r17
			if (not r19) then
				r23 = 0
			end
			r17 = (r21 + (-0.0))
			r21 = clamp(r17, 0.0, 1.0)
			K[15] = r23
			if (not r20) then
				r18 = 0
			end
			K[26] = r18
			if (not r16) then
				r15 = 0
			end
			K[18] = r15
			r23 = (r21 + r12)
			if r19 then
				r21 = (r22 * r4)
				K[15] = r21
			end
			if r19 then
				r21 = (r22 * r6)
				K[17] = r21
			else
				K[17] = 0
			end
			if r20 then
				r21 = (r18 * r2)
				K[30] = r21
			else
				K[30] = 0
			end
			if r20 then
				r21 = (r18 * r7)
				K[22] = r21
			else
				K[22] = 0
			end
			if r16 then
				r21 = (r15 * r5)
				r12 = r21
			else
				r12 = 0
			end
			K[34] = r12
			if r16 then
				r12 = (r15 * r8)
				K[20] = r12
			else
				K[20] = 0
			end
			if r19 then
				r19 = (r22 * r9)
				K[11] = r19
			else
				K[11] = 0
			end
			if r20 then
				r20 = (r18 * r10)
				K[26] = r20
			end
			if r16 then
				r20 = (r15 * r11)
				K[18] = r20
			end
			if (not r16) then
				K[34] = 0
			end
			r16 = (1.0 / r3)
			r3 = (r1 * r16)
			r16 = A.RandomAttr[2]
			r20 = A.RandomAttr[3]
			r15 = (r13 * 2.0)
			r18 = (r13 + r16)
			r19 = (r16 + r20)
			r22 = (r13 + r20)
			r12 = fma(r18, 0.5, (-0.5))
			r18 = fma(r19, 0.5, (-0.5))
			r19 = fma(r22, 0.5, (-0.5))
			r22 = (r19 * 0.001745329238474369)
			r19 = floor(r15)
			r15 = (r12 * 0)
			r12 = (r18 * 0)
			r18 = (r16 * 2.0)
			r21 = (r19 < 0.0)
			r17 = (r21 and 1.0 or 0.0)
			r21 = (r19 > 0.0)
			r19 = (r21 and 1.0 or 0.0)
			r21 = (r3 + (-0.40000000596046448))
			r14 = floor(r18)
			r18 = (0.0 - r17)
			r17 = (r18 + r19)
			r19 = (r20 * 2.0)
			r18 = fma(r21, 0.57692294025563284, 1.4900000095367432)
			r24 = floor(r19)
			r19 = fma(r21, 0, 1)
			r25 = fma(r21, 0.57692294025563284, 1.4900000095367432)
			r21 = (r3 + (-0.15999999642372131))
			r26 = (r3 + (-0.6600000262260437))
			r27 = (r14 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = (r3 + (-0.0099999997764825821))
			r29 = (r14 > 0.0)
			r14 = (r29 and 1.0 or 0.0)
			r29 = fma(0.2500002483526767, r21, 1.4299999475479126)
			r30 = fma(0, r21, 1)
			r31 = fma(0.2500002483526767, r21, 1.4299999475479126)
			r21 = fma(r26, 1.0882353920837664, 1.6399999856948853)
			r32 = fma(r26, 0, 1)
			r33 = fma(r26, 1.0882353920837664, 1.6399999856948853)
			r26 = (r1 * (-0.074000599547213899))
			r34 = (r3 >= 0.0099999997764825821)
			r35 = (r34 and 1.0 or 0.0)
			r34 = (0.0 - r28)
			r28 = (r34 + r14)
			r34 = (r24 < 0.0)
			r14 = (r34 and 1.0 or 0.0)
			r34 = fma(r27, 0, 1.4299999475479126)
			r36 = (r24 > 0.0)
			r24 = (r36 and 1.0 or 0.0)
			r36 = fma(r27, 0, 1)
			r37 = (r3 >= 0.15999999642372131)
			r38 = (r37 and 1.0 or 0.0)
			r37 = fma(r27, 0, 1.4299999475479126)
			r27 = fma(r35, (-1.4299999475479126), 1.4299999475479126)
			r39 = (0.0 - r14)
			r14 = (r39 + r24)
			r24 = fma(r35, (-1.4299999475479126), 1.4299999475479126)
			r39 = fma(r35, (-1), 1)
			r40 = (0.0 - r38)
			r41 = fma(r35, r40, r35)
			r35 = exp2(r26)
			r26 = (r3 >= 0.40000000596046448)
			r40 = (r26 and 1.0 or 0.0)
			r26 = fma(r22, 2.0, 0)
			r22 = fma(r15, 2.0, 0)
			r15 = fma(r12, 2.0, 0)
			r12 = fma(r34, r41, r27)
			r27 = fma(r36, r41, r39)
			r36 = A.InitRotateAttr[1]
			r39 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r42 = (0.0 - r40)
			r43 = fma(r38, r42, r38)
			r38 = fma(r37, r41, r24)
			r37 = (r3 >= 0.6600000262260437)
			r41 = (r37 and 1.0 or 0.0)
			r37 = (r28 * 1)
			r28 = (r14 * 1)
			r14 = fma(r29, r43, r12)
			r29 = (0.0 - r41)
			r12 = fma(r40, r29, r40)
			r29 = A.ScaleAttr[2]
			r40 = fma(r31, r43, r38)
			r31 = fma(r35, (-19.999995231629555), 19.999995231629555)
			r35 = fma(r30, r43, r27)
			r27 = (r17 * 1)
			r17 = A.ScaleAttr[3]
			r30 = (r15 * r28)
			r43 = fma(r18, r12, r14)
			r14 = (r22 * r37)
			r18 = fma(r25, r12, r40)
			r40 = fma(r19, r12, r35)
			r12 = A.ScaleAttr[4]
			r35 = (r26 * r27)
			r19 = fma(r30, (-2.0), r15)
			r15 = fma(r14, (-2.0), r22)
			r22 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = A.LocalVecAttr[1]
			r38 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r42 = (r1 + D[2][4])
			r1 = (r37 * r36)
			r37 = (r27 * r34)
			r27 = (r28 * r39)
			r28 = (0.0 - r3)
			r44 = fma(r41, r28, r41)
			r28 = fma(r35, (-2.0), r26)
			r26 = fma(r1, (-2.0), r36)
			r36 = fma(r37, (-2.0), r34)
			r34 = fma(r27, (-2.0), r39)
			r39 = fma(r21, r44, r43)
			r43 = fma(r33, r44, r18)
			r18 = fma(r32, r44, r40)
			r44 = (r13 + (-0.5))
			r13 = (r20 + (-0.5))
			r20 = (r16 + (-0.5))
			r16 = (r42 * (-3.3219280733895316))
			r40 = exp2(r16)
			r16 = fma((-0.43429447842558044), r40, 0.43429447842558044)
			r40 = (0.0 - r16)
			r16 = (r42 + r40)
			r40 = (r16 * 1.1111111129507607)
			r16 = (r40 * 0)
			r40 = (r16 * 0)
			r32 = (r16 * (-1))
			r33 = (r16 * 0)
			r16 = (r42 * (-3.3219280733895316))
			r42 = exp2(r16)
			r16 = fma(r42, (-1.1111111129507607), 1.1111111129507607)
			r42 = fma(r16, r25, r40)
			r40 = fma(r16, r38, r32)
			r32 = fma(r44, 0, r26)
			r26 = fma(r13, 0, r36)
			r13 = fma(r20, 6.2831854820251465, r34)
			r20 = fma(r3, 1, r18)
			r18 = fma(r42, r12, r22)
			r22 = fma(r40, r12, r14)
			r14 = fma(r3, 2.0099999904632568, r39)
			r39 = fma(r15, r31, r32)
			r15 = fma(r28, r31, r26)
			r28 = fma(r19, r31, r13)
			r13 = (r18 * r9)
			r9 = (r20 * r29)
			r20 = (r23 * r14)
			r14 = fma(r16, r24, r33)
			r16 = (r18 * r6)
			r6 = fma(r22, r10, r13)
			r13 = A.EmtMat0Attr[4]
			K[28] = (r9 * D[3][3])
			r9 = cos(r39)
			r10 = A.EmtMat1Attr[4]
			r33 = (r18 * r4)
			r4 = sin(r39)
			K[27] = (r20 * D[3][2])
			r20 = cos(r15)
			r39 = fma(r14, r12, r30)
			r14 = sin(r28)
			r12 = fma(r22, r7, r16)
			r16 = cos(r28)
			r28 = fma(r3, 2.0099999904632568, r43)
			r3 = sin(r15)
			r15 = A.EmtMat2Attr[4]
			r43 = fma(r22, r2, r33)
			r22 = (r28 * r17)
			r17 = fma(r39, r11, r6)
			r6 = fma(r39, r8, r12)
			K[21] = (r20 * r9)
			r12 = fma(r39, r5, r43)
			r5 = (r9 * r14)
			r43 = (r9 * r16)
			r9 = (r4 * r16)
			K[32] = (r20 * r16)
			K[31] = (r20 * r4)
			K[25] = (r20 * r14)
			K[29] = (r22 * D[3][4])
			r22 = (r4 * r14)
			K[7] = (0.0 - r3)
			K[33] = (r12 + r13)
			K[9] = (r6 + r10)
			K[8] = fma(r3, r43, r22)
			r6 = (0.0 - W[17][1])
			r10 = (K[33] + r6)
			r6 = (0.0 - r5)
			K[14] = fma(r3, r9, r6)
			r6 = (0.0 - r9)
			K[12] = fma(r3, r5, r6)
			K[16] = fma(r3, r22, r43)
			r43 = (0.0 - W[17][2])
			r3 = (K[9] + r43)
			r43 = (r10 * r10)
			K[19] = (r17 + r15)
			r17 = fma(r3, r3, r43)
			r43 = (0.0 - W[17][3])
			r3 = (K[19] + r43)
			r43 = fma(r3, r3, r17)
			r3 = sqrt(r43)
			r43 = mn(r3, 5)
			K[13] = (r43 * 0.20000000000000001)
			K[23] = (0.0 - K[33])
			K[24] = (0.0 - K[9])
			K[10] = (0.0 - K[19])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[28] * r8)
			r8 = (K[27] * r6)
			r6 = (r5 * K[7])
			r9 = (r5 * K[21])
			r10 = (K[29] * r7)
			r7 = fma(r8, K[32], r6)
			r6 = (r5 * K[31])
			r11 = fma(r8, K[8], r9)
			r9 = fma(K[25], r10, r7)
			r7 = (0.0 * r5)
			r5 = fma(K[12], r10, r11)
			r11 = (0.0 + r9)
			r9 = fma(r8, K[14], r6)
			r6 = fma(0.0, r8, r7)
			r8 = (0.0 + r5)
			r5 = (r11 * K[15])
			r7 = fma(K[16], r10, r9)
			r9 = (r11 * K[17])
			r12 = fma(0.0, r10, r6)
			r6 = fma(r8, K[30], r5)
			r5 = (0.0 + r7)
			r7 = (r11 * K[11])
			r11 = fma(r8, K[22], r9)
			r9 = (r12 + 1.0)
			r12 = fma(r5, K[34], r6)
			r6 = fma(r8, K[26], r7)
			r7 = fma(r5, K[20], r11)
			r11 = fma(K[33], r9, r12)
			r12 = fma(r5, K[18], r6)
			r6 = fma(K[9], r9, r7)
			r7 = (K[23] + r11)
			r11 = fma(K[19], r9, r12)
			r9 = (K[24] + r6)
			r6 = fma(K[13], r7, K[33])
			r7 = (K[10] + r11)
			r11 = fma(K[13], r9, K[9])
			r9 = (r6 * W[0][1])
			r12 = fma(K[13], r7, K[19])
			r7 = (r6 * W[1][1])
			r5 = (r6 * W[2][1])
			r8 = fma(r11, W[0][2], r9)
			r9 = (r6 * W[9][1])
			r10 = fma(r11, W[1][2], r7)
			r7 = fma(r11, W[2][2], r5)
			r5 = fma(r12, W[0][3], r8)
			r8 = (r6 * W[3][1])
			r13 = fma(r12, W[1][3], r10)
			r10 = fma(r12, W[2][3], r7)
			r7 = (r5 + W[0][4])
			r5 = fma(r11, W[3][2], r8)
			r8 = (r13 + W[1][4])
			r13 = (r10 + W[2][4])
			r10 = (r7 * W[7][1])
			r14 = (r7 * W[6][1])
			r7 = fma(r12, W[3][3], r5)
			r5 = (r13 + 0)
			r13 = fma(r8, W[7][2], r10)
			r10 = fma(r8, W[6][2], r14)
			r14 = (r7 + W[3][4])
			r7 = fma(r5, W[7][3], r13)
			r13 = (r6 * W[11][1])
			r8 = (r6 * W[8][1])
			r6 = fma(r5, W[6][3], r10)
			r10 = fma(r11, W[9][2], r9)
			r9 = fma(r14, W[7][4], r7)
			r7 = fma(r11, W[11][2], r13)
			r13 = (1.0 / r9)
			r9 = fma(r11, W[8][2], r8)
			r11 = fma(r14, W[6][4], r6)
			r6 = fma(r12, W[9][3], r10)
			r10 = fma(r12, W[11][3], r7)
			r7 = fma(r12, W[8][3], r9)
			r9 = (r6 + W[9][4])
			r6 = (r10 + W[11][4])
			r10 = (r11 * r13)
			r13 = (r7 + W[8][4])
			r7 = (r10 * r6)
			r2 = r13
			r4 = r9
			r1 = r7
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

