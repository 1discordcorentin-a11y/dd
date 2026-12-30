-- oink.industries
-- lua source: lua/zarev/vp/za0042/ew0042_bullet__ring.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45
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
			r12 = A.ScaleAttr[1]
			r13 = (r4 * r4)
			r14 = (r2 * r2)
			r15 = (r5 * r5)
			r16 = fma(r6, r6, r13)
			r13 = fma(r7, r7, r14)
			r14 = A.RandomAttr[1]
			r17 = fma(r8, r8, r15)
			r15 = fma(r9, r9, r16)
			r16 = fma(r10, r10, r13)
			r13 = sqrt(r15)
			r18 = fma(r11, r11, r17)
			r17 = sqrt(r16)
			r19 = sqrt(r18)
			r20 = (r13 > 0.0)
			r21 = (r17 > 0.0)
			r17 = (r19 > 0.0)
			r22 = mn(0.0, r14)
			r23 = r15
			r24 = r13
			r13 = r19
			if r20 then
				r19 = rsq(r15)
				r23 = r19
			end
			if r21 then
				r19 = rsq(r16)
				r16 = r19
			else
				r16 = 0
			end
			r19 = r16
			if r17 then
				r16 = rsq(r18)
				r24 = r16
			end
			if (not r20) then
				r13 = 0
			end
			r16 = (r22 + (-0.0))
			r22 = clamp(r16, 0.0, 1.0)
			K[20] = r13
			if (not r21) then
				r19 = 0
			end
			K[9] = r19
			r13 = (r22 + r12)
			if r20 then
				r22 = (r23 * r4)
				K[20] = r22
			end
			if r20 then
				r22 = (r23 * r6)
				K[14] = r22
			else
				K[14] = 0
			end
			if r21 then
				r22 = (r19 * r2)
				K[26] = r22
			else
				K[26] = 0
			end
			if r21 then
				r22 = (r19 * r7)
				K[10] = r22
			else
				K[10] = 0
			end
			if r20 then
				r20 = (r23 * r9)
				K[30] = r20
			else
				K[30] = 0
			end
			if r21 then
				r21 = (r19 * r10)
				K[9] = r21
			end
			if r17 then
				r21 = (r24 * r5)
				r19 = r21
			else
				r19 = 0
			end
			K[19] = r19
			if r17 then
				r19 = (r24 * r8)
				K[17] = r19
			else
				K[17] = 0
			end
			if r17 then
				r19 = (r24 * r11)
				K[28] = r19
			else
				K[28] = 0
			end
			if (not r17) then
				K[19] = 0
			end
			r17 = (1.0 / r3)
			r3 = (r1 * r17)
			r17 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r24 = (r3 + 0)
			r21 = (r3 + (-0.61000001430511475))
			r20 = (r14 + r17)
			r23 = (r3 >= 0)
			r22 = (r23 and 1.0 or 0.0)
			r23 = (r17 + r19)
			r12 = (r14 + r19)
			r16 = fma(r20, 0.5, (-0.5))
			r20 = fma(r24, 12.28571443776695, 1)
			r18 = fma(r23, 0.5, (-0.5))
			r23 = fma(r12, 0.5, (-0.5))
			r12 = fma(r24, 12.28571443776695, 1)
			r15 = fma(r24, 12.28571443776695, 1)
			r24 = (r14 * 2.0)
			r25 = floor(r24)
			r24 = (r25 < 0.0)
			r26 = (r24 and 1.0 or 0.0)
			r24 = (r25 > 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r3 + (-0.17000000178813934))
			r27 = (r17 * 2.0)
			r28 = (r19 * 2.0)
			r29 = floor(r27)
			r27 = (0.0 - r26)
			r26 = (r27 + r25)
			r25 = floor(r28)
			r28 = (r3 + (-0.33000001311302185))
			r27 = fma(1.8124996332917622, r24, 2.4500000476837158)
			r30 = fma(1.8124996332917622, r24, 2.4500000476837158)
			r31 = fma(1.8124996332917622, r24, 2.4500000476837158)
			r24 = fma(r28, 0.42857101802923414, 2.7400000095367432)
			r32 = fma(r28, 0.42857101802923414, 2.7400000095367432)
			r33 = fma(r28, 0.42857101802923414, 2.7400000095367432)
			r28 = fma(0.35897464112653399, r21, 2.8599998950958252)
			r34 = (r3 + (-0.070000000298023224))
			r35 = (r29 < 0.0)
			r36 = (r35 and 1.0 or 0.0)
			r35 = fma(0.35897464112653399, r21, 2.8599998950958252)
			r37 = (r29 > 0.0)
			r29 = (r37 and 1.0 or 0.0)
			r37 = fma(0.35897464112653399, r21, 2.8599998950958252)
			r21 = fma(5.9000002458691556, r34, 1.8600000143051147)
			r38 = fma(5.9000002458691556, r34, 1.8600000143051147)
			r39 = fma(5.9000002458691556, r34, 1.8600000143051147)
			r34 = (r25 < 0.0)
			r40 = (r34 and 1.0 or 0.0)
			r34 = (r25 > 0.0)
			r25 = (r34 and 1.0 or 0.0)
			r34 = (0.0 - r36)
			r36 = (r34 + r29)
			r29 = fma(r22, (-1), 1)
			r34 = (r3 >= 0.070000000298023224)
			r41 = (r34 and 1.0 or 0.0)
			r34 = (r16 * 0)
			r16 = (0.0 - r40)
			r40 = (r16 + r25)
			r25 = fma(r22, (-1), 1)
			r16 = (r18 * 0)
			r18 = fma(r22, (-1), 1)
			r42 = (0.0 - r41)
			r43 = fma(r22, r42, r22)
			r22 = (r23 * 0)
			r23 = fma(r34, 2.0, 0)
			r34 = (r3 >= 0.17000000178813934)
			r42 = (r34 and 1.0 or 0.0)
			r34 = fma(r16, 2.0, 0)
			r16 = fma(r12, r43, r18)
			r12 = fma(r22, 2.0, 0)
			r22 = (0.0 - r42)
			r18 = fma(r41, r22, r41)
			r41 = fma(r20, r43, r25)
			r20 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r44 = (r3 >= 0.33000001311302185)
			r45 = (r44 and 1.0 or 0.0)
			r44 = fma(r15, r43, r29)
			r43 = fma(r21, r18, r16)
			r21 = fma(r38, r18, r41)
			r38 = (0.0 - r45)
			r41 = fma(r42, r38, r42)
			r38 = (r36 * 0)
			r36 = (r26 * 0)
			r26 = (r40 * 0)
			r40 = fma(r39, r18, r44)
			r39 = A.ScaleAttr[3]
			r18 = fma(r27, r41, r43)
			r27 = fma(r30, r41, r21)
			r30 = (r23 * r38)
			r21 = (r12 * r36)
			r43 = (r34 * r26)
			r44 = fma(r31, r41, r40)
			r40 = A.ScaleAttr[2]
			r41 = (r3 >= 0.61000001430511475)
			r31 = (r41 and 1.0 or 0.0)
			r41 = fma(r30, (-2.0), r23)
			r23 = (r26 * r25)
			r26 = fma(r21, (-2.0), r12)
			r21 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r30 = A.LocalVecAttr[3]
			r42 = (r1 + D[2][4])
			r16 = fma(r43, (-2.0), r34)
			r43 = (0.0 - r31)
			r34 = fma(r45, r43, r45)
			r45 = (r36 * r22)
			r36 = (r38 * r20)
			r38 = fma(r23, (-2.0), r25)
			r23 = (r3 >= 1)
			r3 = (r23 and 1.0 or 0.0)
			r23 = (r42 * r42)
			r25 = fma(r24, r34, r18)
			r18 = fma(r32, r34, r27)
			r27 = fma(r33, r34, r44)
			r34 = fma(r45, (-2.0), r22)
			r22 = fma(r36, (-2.0), r20)
			r36 = (r23 * 0)
			r23 = (r14 + (-0.5))
			r14 = (0.0 - r3)
			r20 = fma(r31, r14, r31)
			r31 = (r19 + (-0.5))
			r19 = (r17 + (-0.5))
			r17 = (r36 * 0.5)
			r14 = (r17 * (-1))
			r17 = (r36 * 0.5)
			r45 = (r17 * 0)
			r17 = (r36 * 0.5)
			r36 = (r17 * 0)
			r17 = fma(r23, 0, r22)
			r23 = A.ScaleAttr[4]
			r22 = fma(r31, 0, r34)
			r34 = fma(r19, 0, r38)
			r38 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r44 = fma(r28, r20, r25)
			r28 = fma(r35, r20, r18)
			r35 = fma(r26, r1, r22)
			r22 = fma(r41, r1, r17)
			r17 = fma(r37, r20, r27)
			r37 = fma(r16, r1, r34)
			r34 = fma(r3, 3, r44)
			r44 = fma(r3, 3, r28)
			r28 = fma(r42, r21, r36)
			r36 = fma(r42, r12, r14)
			r12 = cos(r35)
			r14 = (r13 * r34)
			r34 = (r44 * r40)
			r40 = fma(r42, r30, r45)
			r45 = fma(r3, 3, r17)
			r3 = cos(r22)
			r17 = sin(r22)
			K[23] = (r14 * D[3][2])
			r14 = sin(r35)
			K[21] = (r34 * D[3][3])
			r34 = sin(r37)
			r35 = cos(r37)
			r37 = fma(r28, r23, r38)
			r38 = fma(r36, r23, r19)
			r19 = fma(r40, r23, r31)
			r23 = (r45 * r39)
			r39 = (r37 * r6)
			K[7] = (r12 * r3)
			K[8] = (r23 * D[3][4])
			r23 = (r3 * r34)
			r6 = (r17 * r34)
			r45 = (r3 * r35)
			r3 = (r17 * r35)
			K[12] = (r12 * r35)
			K[13] = (0.0 - r14)
			K[11] = (r12 * r17)
			K[15] = (r12 * r34)
			K[16] = fma(r14, r45, r6)
			r34 = (r37 * r9)
			r9 = (0.0 - r3)
			K[18] = fma(r14, r23, r9)
			r9 = (0.0 - r23)
			K[27] = fma(r14, r3, r9)
			r9 = A.EmtMat0Attr[4]
			r3 = fma(r38, r10, r34)
			r34 = A.EmtMat1Attr[4]
			K[29] = fma(r14, r6, r45)
			r45 = (r37 * r4)
			r37 = A.EmtMat2Attr[4]
			r4 = fma(r38, r7, r39)
			r7 = fma(r38, r2, r45)
			r45 = fma(r19, r8, r4)
			r4 = fma(r19, r5, r7)
			K[24] = (r4 + r9)
			r9 = fma(r19, r11, r3)
			K[22] = (r45 + r34)
			K[25] = (r9 + r37)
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[21] * r8)
			r8 = (K[23] * r6)
			r6 = (r5 * K[13])
			r9 = (r5 * K[7])
			r10 = (K[8] * r7)
			r7 = fma(r8, K[12], r6)
			r6 = fma(r8, K[16], r9)
			r9 = (r5 * K[11])
			r11 = fma(K[15], r10, r7)
			r7 = fma(r10, K[18], r6)
			r6 = (0.0 + r11)
			r11 = fma(r8, K[27], r9)
			r9 = (0.0 * r5)
			r5 = (0.0 + r7)
			r7 = (r6 * K[20])
			r12 = fma(r10, K[29], r11)
			r11 = fma(0.0, r8, r9)
			r9 = (r6 * K[14])
			r8 = fma(r5, K[26], r7)
			r7 = (0.0 + r12)
			r12 = fma(0.0, r10, r11)
			r10 = (r6 * K[30])
			r6 = fma(r5, K[10], r9)
			r9 = fma(r7, K[19], r8)
			r8 = (r12 + 1.0)
			r12 = fma(r5, K[9], r10)
			r10 = fma(r7, K[17], r6)
			r6 = fma(K[24], r8, r9)
			r9 = fma(r7, K[28], r12)
			r7 = fma(K[22], r8, r10)
			r10 = (r6 * W[0][1])
			r12 = fma(K[25], r8, r9)
			r9 = (r6 * W[1][1])
			r8 = (r6 * W[2][1])
			r5 = (r6 * W[9][1])
			r11 = fma(r7, W[0][2], r10)
			r10 = fma(r7, W[1][2], r9)
			r9 = fma(r7, W[2][2], r8)
			r8 = (r6 * W[3][1])
			r13 = fma(r7, W[9][2], r5)
			r5 = fma(r12, W[0][3], r11)
			r11 = fma(r12, W[1][3], r10)
			r10 = fma(r12, W[2][3], r9)
			r9 = fma(r7, W[3][2], r8)
			r8 = fma(r12, W[9][3], r13)
			r13 = (r5 + W[0][4])
			r5 = (r11 + W[1][4])
			r11 = (r10 + W[2][4])
			r10 = fma(r12, W[3][3], r9)
			r9 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r11 + 0.20000000298023224)
			r11 = (r10 + W[3][4])
			r10 = fma(r5, W[7][2], r9)
			r9 = fma(r5, W[6][2], r14)
			r5 = (r6 * W[11][1])
			r14 = (r6 * W[8][1])
			r6 = fma(r13, W[7][3], r10)
			r10 = fma(r13, W[6][3], r9)
			r9 = fma(r7, W[11][2], r5)
			r5 = fma(r7, W[8][2], r14)
			r7 = fma(r11, W[7][4], r6)
			r6 = fma(r11, W[6][4], r10)
			r10 = (1.0 / r7)
			r7 = fma(r12, W[11][3], r9)
			r9 = fma(r12, W[8][3], r5)
			r12 = (r8 + W[9][4])
			r8 = (r7 + W[11][4])
			r7 = (r9 + W[8][4])
			r9 = (r6 * r10)
			r10 = (r9 * r8)
			r4 = r7
			r3 = r12
			r1 = r10
			r2 = r8
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

