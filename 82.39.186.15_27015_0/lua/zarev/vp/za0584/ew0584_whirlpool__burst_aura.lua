-- oink.industries
-- lua source: lua/zarev/vp/za0584/ew0584_whirlpool__burst_aura.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			r12 = A.RandomAttr[1]
			r13 = (r2 * r2)
			r14 = (r5 * r5)
			r15 = (r4 * r4)
			r16 = fma(r7, r7, r13)
			r13 = fma(r8, r8, r14)
			r14 = fma(r6, r6, r15)
			r15 = fma(r10, r10, r16)
			r16 = fma(r11, r11, r13)
			r13 = sqrt(r15)
			r17 = fma(r9, r9, r14)
			r14 = sqrt(r16)
			r18 = mn(0.0, r12)
			r19 = sqrt(r17)
			r20 = (r18 + (-0.0))
			r18 = clamp(r20, 0.0, 1.0)
			r20 = (r13 > 0.0)
			r13 = (r14 > 0.0)
			r21 = (r19 > 0.0)
			r19 = A.ScaleAttr[1]
			r22 = r14
			r14 = r17
			r23 = r19
			if (not r20) then
				r22 = 0
			end
			r24 = r22
			if r20 then
				r22 = rsq(r15)
				r24 = r22
			end
			K[18] = r24
			if r13 then
				r22 = rsq(r16)
				r16 = r22
			else
				r16 = 0
			end
			r22 = r16
			if r21 then
				r16 = rsq(r17)
				r14 = r16
			end
			if (not r13) then
				r22 = 0
			end
			K[26] = r22
			if r20 then
				r16 = (r24 * r2)
				K[23] = r16
			else
				K[23] = 0
			end
			if r20 then
				r16 = (r24 * r7)
				K[25] = r16
			else
				K[25] = 0
			end
			r16 = (r18 + r19)
			if r13 then
				r19 = (r22 * r5)
				K[20] = r19
			else
				K[20] = 0
			end
			if r13 then
				r19 = (r22 * r8)
				K[27] = r19
			else
				K[27] = 0
			end
			if r21 then
				r19 = (r14 * r4)
				r23 = r19
			end
			K[34] = r23
			if r21 then
				r23 = (r14 * r6)
				K[28] = r23
			else
				K[28] = 0
			end
			if r21 then
				r23 = (r14 * r9)
				K[14] = r23
			else
				K[14] = 0
			end
			if r20 then
				r20 = (r24 * r10)
				K[18] = r20
			end
			if r13 then
				r13 = (r22 * r11)
				K[26] = r13
			end
			if (not r21) then
				K[34] = 0
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r20 = A.RandomAttr[2]
			r24 = A.RandomAttr[3]
			r23 = A.EmtMat0Attr[4]
			r14 = (r12 * 2.0)
			r19 = (r3 + (-0.10000000149011612))
			r18 = floor(r14)
			r14 = (r3 >= 0)
			r17 = (r14 and 1.0 or 0.0)
			r14 = (r9 * r21)
			r9 = (r6 * r21)
			r6 = (r4 * r21)
			r21 = (r12 + r20)
			r4 = (r3 + 0)
			r15 = fma(r10, r13, r14)
			r14 = fma(r7, r13, r9)
			r7 = fma(r2, r13, r6)
			r13 = (r20 + r24)
			r6 = (r12 + r24)
			r2 = fma(r11, r22, r15)
			r15 = fma(r8, r22, r14)
			r14 = fma(r21, 0.5, (-0.5))
			r21 = fma(r5, r22, r7)
			r22 = fma(r13, 0.5, (-0.5))
			r13 = fma(r6, 0.5, (-0.5))
			r6 = (r20 * 2.0)
			r5 = (r18 < 0.0)
			r7 = (r5 and 1.0 or 0.0)
			r5 = (r24 * 2.0)
			r8 = (r18 > 0.0)
			r18 = (r8 and 1.0 or 0.0)
			r8 = floor(r6)
			r6 = floor(r5)
			r5 = fma(3.7999998956918732, r4, 0.75)
			r11 = fma(3.7999998956918732, r4, 0.49000000953674316)
			r9 = fma(3.7999998956918732, r4, 0.75)
			r4 = (r3 + (-0.25))
			r10 = (0.0 - r7)
			r7 = (r10 + r18)
			r18 = fma(2.4000001192092908, r19, 1.1299999952316284)
			r10 = fma(1.4000002682209043, r19, 0.87000000476837158)
			r25 = fma(2.4000001192092908, r19, 1.1299999952316284)
			r19 = (r3 + (-0.69999998807907104))
			r26 = fma(1.5000002031976536, r4, 1.4900000095367432)
			r27 = (r8 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma(0.72727257949261548, r4, 1.0800000429153442)
			r29 = (r8 > 0.0)
			r8 = (r29 and 1.0 or 0.0)
			r29 = fma(1.5000002031976536, r4, 1.4900000095367432)
			r4 = (r6 < 0.0)
			r30 = (r4 and 1.0 or 0.0)
			r4 = fma(0.13333320087857242, r19, 2.0399999618530273)
			r31 = (r6 > 0.0)
			r6 = (r31 and 1.0 or 0.0)
			r31 = A.EmtMat1Attr[4]
			r32 = fma(0.03333369758392582, r19, 1.309999942779541)
			r33 = fma(0.13333320087857242, r19, 2.0399999618530273)
			r19 = (0.0 - r28)
			r28 = (r19 + r8)
			r19 = (r3 + (-0.4699999988079071))
			r8 = (r14 * 0)
			r14 = (r13 * 0)
			K[21] = (r21 + r23)
			r21 = (r3 >= 0.10000000149011612)
			r23 = (r21 and 1.0 or 0.0)
			r21 = fma(0.95652138984043955, r19, 1.8200000524520874)
			r13 = fma(0.30434755003518615, r19, 1.2400000095367432)
			r34 = fma(0.95652138984043955, r19, 1.8200000524520874)
			r19 = (0.0 - r30)
			r30 = (r19 + r6)
			r19 = (r22 * 0)
			r22 = fma(r8, 2.0, 0)
			r8 = fma(r14, 2.0, 0)
			r14 = fma(r17, (-0.75), 0.75)
			r6 = fma(r19, 2.0, 0)
			r19 = fma(r17, (-0.49000000953674316), 0.49000000953674316)
			r35 = fma(r17, (-0.75), 0.75)
			K[17] = (r15 + r31)
			r15 = (0.0 - r23)
			r31 = fma(r17, r15, r17)
			r17 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r36 = A.InitRotateAttr[3]
			r37 = (r28 * 0)
			r28 = (r3 >= 0.25)
			r38 = (r28 and 1.0 or 0.0)
			r28 = (r30 * 0)
			r30 = fma(r5, r31, r14)
			r14 = fma(r11, r31, r19)
			r19 = (r3 >= 0.4699999988079071)
			r11 = (r19 and 1.0 or 0.0)
			r19 = fma(r9, r31, r35)
			r35 = (0.0 - r38)
			r31 = fma(r23, r35, r23)
			r23 = (r7 * 0)
			r7 = (r6 * r28)
			r35 = (0.0 - r11)
			r9 = fma(r38, r35, r38)
			r35 = (r22 * r37)
			r38 = fma(r18, r31, r30)
			r30 = fma(r10, r31, r14)
			r10 = fma(r25, r31, r19)
			r25 = (r8 * r23)
			r19 = fma(r7, (-2.0), r6)
			r7 = fma(r35, (-2.0), r22)
			r35 = fma(r26, r9, r38)
			r38 = fma(r27, r9, r30)
			r27 = (r3 >= 0.69999998807907104)
			r30 = (r27 and 1.0 or 0.0)
			r27 = (r28 * r15)
			r28 = (r23 * r36)
			r23 = (r37 * r17)
			r37 = fma(r29, r9, r10)
			r29 = (0.0 - r30)
			r9 = fma(r11, r29, r11)
			r29 = A.ScaleAttr[2]
			r11 = (r3 >= 1)
			r3 = (r11 and 1.0 or 0.0)
			r11 = fma(r27, (-2.0), r15)
			r27 = fma(r28, (-2.0), r36)
			r28 = (r24 + (-0.5))
			r24 = fma(r23, (-2.0), r17)
			r23 = A.ScaleAttr[3]
			r17 = fma(r13, r9, r38)
			r13 = (0.0 - r3)
			r38 = fma(r30, r13, r30)
			r30 = fma(r21, r9, r35)
			r21 = (r20 + (-0.5))
			r20 = fma(r28, 0, r27)
			r27 = (r12 + (-0.5))
			r12 = fma(r34, r9, r37)
			r34 = A.EmtMat2Attr[4]
			r37 = fma(r32, r38, r17)
			r32 = fma(r4, r38, r30)
			r4 = fma(r25, (-2.0), r8)
			r8 = fma(r21, 0, r11)
			r11 = fma(r27, 0, r24)
			r27 = fma(r33, r38, r12)
			r33 = fma(r3, 1.3200000524520874, r37)
			r37 = fma(r3, 2.0799999237060547, r32)
			r32 = fma(r4, r1, r20)
			r4 = fma(r19, r1, r8)
			r19 = fma(r7, r1, r11)
			r7 = fma(r3, 2.0799999237060547, r27)
			r3 = (r33 * r29)
			r33 = (r16 * r37)
			r16 = (r7 * r23)
			r7 = sin(r32)
			r23 = cos(r4)
			K[8] = (r3 * D[3][3])
			r3 = cos(r32)
			K[9] = (r33 * D[3][2])
			r33 = sin(r19)
			r32 = (0.0 - W[17][1])
			r37 = (K[21] + r32)
			r32 = cos(r19)
			K[16] = (r2 + r34)
			r2 = sin(r4)
			K[33] = (r16 * D[3][4])
			r16 = (r37 * r37)
			r37 = (0.0 - W[17][2])
			r4 = (K[17] + r37)
			K[22] = (0.0 - r7)
			K[24] = (r3 * r23)
			r37 = (r23 * r33)
			r34 = (r23 * r32)
			K[7] = (r3 * r32)
			r23 = (r33 * r2)
			r19 = (r32 * r2)
			K[30] = (r3 * r33)
			K[31] = (r3 * r2)
			K[29] = fma(r7, r34, r23)
			r2 = fma(r4, r4, r16)
			r4 = (0.0 - r19)
			K[12] = fma(r7, r37, r4)
			r4 = (0.0 - r37)
			K[11] = fma(r7, r19, r4)
			K[32] = fma(r7, r23, r34)
			r34 = (0.0 - W[17][3])
			r7 = (K[16] + r34)
			r34 = fma(r7, r7, r2)
			r2 = sqrt(r34)
			r34 = mx(r2, 20)
			K[10] = (r34 * 0.050000000000000003)
			K[13] = (0.0 - K[21])
			K[19] = (0.0 - K[17])
			K[15] = (0.0 - K[16])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r5)
			r5 = (K[9] * r8)
			r8 = (K[33] * r7)
			r7 = (r6 * K[22])
			r9 = fma(r5, K[24], r7)
			r7 = (r6 * K[7])
			r10 = (r6 * K[30])
			r11 = fma(K[31], r8, r9)
			r9 = fma(r5, K[29], r7)
			r7 = (0.0 * r6)
			r6 = fma(r5, K[12], r10)
			r10 = (0.0 + r11)
			r11 = fma(K[11], r8, r9)
			r9 = fma(0.0, r5, r7)
			r7 = fma(K[32], r8, r6)
			r6 = (0.0 + r11)
			r11 = (r10 * K[34])
			r5 = fma(0.0, r8, r9)
			r9 = (r10 * K[28])
			r8 = (r10 * K[14])
			r10 = (0.0 + r7)
			r7 = fma(r6, K[23], r11)
			r11 = (r5 + 1.0)
			r5 = fma(r6, K[25], r9)
			r9 = fma(r6, K[18], r8)
			r8 = fma(r10, K[20], r7)
			r7 = fma(r10, K[27], r5)
			r5 = fma(r10, K[26], r9)
			r9 = fma(K[21], r11, r8)
			r8 = fma(K[17], r11, r7)
			r7 = fma(K[16], r11, r5)
			r5 = (K[13] + r9)
			r9 = (K[19] + r8)
			r8 = (K[15] + r7)
			r7 = fma(K[10], r5, K[21])
			r5 = fma(K[10], r9, K[17])
			r9 = fma(K[10], r8, K[16])
			r8 = (r7 * W[0][1])
			r11 = (r7 * W[1][1])
			r10 = (r7 * W[2][1])
			r6 = fma(r5, W[0][2], r8)
			r8 = fma(r5, W[1][2], r11)
			r11 = fma(r5, W[2][2], r10)
			r10 = (r7 * W[3][1])
			r12 = fma(r9, W[0][3], r6)
			r6 = fma(r9, W[1][3], r8)
			r8 = fma(r9, W[2][3], r11)
			r11 = fma(r5, W[3][2], r10)
			r10 = (r12 + W[0][4])
			r12 = (r6 + W[1][4])
			r6 = (r8 + W[2][4])
			r8 = fma(r9, W[3][3], r11)
			r11 = (r10 * W[7][1])
			r13 = (r6 + 0.20000000298023224)
			r6 = (r10 * W[6][1])
			r10 = fma(r12, W[7][2], r11)
			r11 = (r7 * W[9][1])
			r14 = (r8 + W[3][4])
			r8 = (r7 * W[8][1])
			r15 = fma(r12, W[6][2], r6)
			r6 = fma(r13, W[7][3], r10)
			r10 = (r7 * W[11][1])
			r7 = fma(r5, W[9][2], r11)
			r11 = fma(r5, W[8][2], r8)
			r8 = fma(r13, W[6][3], r15)
			r15 = fma(r14, W[7][4], r6)
			r6 = fma(r5, W[11][2], r10)
			r10 = (1.0 / r15)
			r15 = fma(r9, W[9][3], r7)
			r7 = fma(r14, W[6][4], r8)
			r8 = fma(r9, W[8][3], r11)
			r11 = fma(r9, W[11][3], r6)
			r6 = (r15 + W[9][4])
			r15 = (r8 + W[8][4])
			r8 = (r11 + W[11][4])
			r11 = (r7 * r10)
			r7 = (r11 * r8)
			r4 = r15
			r2 = r6
			r1 = r7
			r3 = r8
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

