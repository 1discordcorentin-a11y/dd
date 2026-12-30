-- oink.industries
-- lua source: lua/zarev/vp/za0033/ew0033_bullet__ring_wind.lua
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
			r13 = (r17 > 0.0)
			r21 = (r19 > 0.0)
			r22 = mn(0.0, r14)
			r23 = r15
			r24 = r17
			r17 = r16
			r25 = r19
			if r20 then
				r19 = rsq(r15)
				r23 = r19
			end
			if r13 then
				r19 = rsq(r16)
				r16 = r19
			else
				r16 = 0
			end
			r19 = r16
			if r21 then
				r16 = rsq(r18)
				r24 = r16
			end
			r16 = (r22 + (-0.0))
			r22 = clamp(r16, 0.0, 1.0)
			if (not r13) then
				r19 = 0
			end
			K[14] = r19
			if (not r21) then
				r17 = 0
			end
			K[21] = r17
			if (not r21) then
				r25 = 0
			end
			r17 = (r22 + r12)
			K[19] = r25
			if r20 then
				r25 = (r23 * r4)
				K[18] = r25
			else
				K[18] = 0
			end
			if r20 then
				r25 = (r23 * r6)
				K[9] = r25
			else
				K[9] = 0
			end
			if r13 then
				r25 = (r19 * r2)
				K[22] = r25
			else
				K[22] = 0
			end
			if r13 then
				r25 = (r19 * r7)
				K[17] = r25
			else
				K[17] = 0
			end
			if r20 then
				r20 = (r23 * r9)
				K[23] = r20
			else
				K[23] = 0
			end
			if r13 then
				r13 = (r19 * r10)
				K[14] = r13
			end
			if r21 then
				r13 = (r24 * r5)
				r19 = r13
			else
				r19 = 0
			end
			K[16] = r19
			if r21 then
				r19 = (r24 * r8)
				K[19] = r19
			end
			if r21 then
				r19 = (r24 * r11)
				K[21] = r19
			end
			if (not r21) then
				K[16] = 0
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r24 = (r14 + r21)
			r13 = (r21 + r19)
			r20 = (r14 + r19)
			r23 = fma(r24, 0.5, (-0.5))
			r24 = fma(r13, 0.5, (-0.5))
			r13 = fma(r20, 0.5, (-0.5))
			r20 = (r14 * 2.0)
			r25 = floor(r20)
			r20 = (r21 * 2.0)
			r22 = floor(r20)
			r20 = (r19 * 2.0)
			r12 = floor(r20)
			r20 = (r25 < 0.0)
			r16 = (r20 and 1.0 or 0.0)
			r20 = (r3 + 0)
			r18 = (r25 > 0.0)
			r25 = (r18 and 1.0 or 0.0)
			r18 = fma(r20, 1.8759046867772273, 0.30000001192092896)
			r15 = (0.0 - r16)
			r16 = (r15 + r25)
			r15 = fma(r20, 0, 1)
			r25 = fma(r20, 1.8759046867772273, 0.30000001192092896)
			r20 = (r3 + (-0.20999999344348907))
			r26 = (r3 + (-0.44999998807907104))
			r27 = (r22 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = (r22 > 0.0)
			r22 = (r27 and 1.0 or 0.0)
			r27 = fma(0.47979182083936134, r20, 0.69393998384475708)
			r29 = fma(0, r20, 1)
			r30 = fma(0.47979182083936134, r20, 0.69393998384475708)
			r20 = (r12 < 0.0)
			r31 = (r20 and 1.0 or 0.0)
			r20 = fma(0.34710905016315957, r26, 0.8090900182723999)
			r32 = (r12 > 0.0)
			r12 = (r32 and 1.0 or 0.0)
			r32 = (0.0 - r28)
			r28 = (r32 + r22)
			r22 = fma(0, r26, 1)
			r32 = fma(0.34710905016315957, r26, 0.8090900182723999)
			r26 = (0.0 - r31)
			r31 = (r26 + r12)
			r26 = (r3 >= 0)
			r12 = (r26 and 1.0 or 0.0)
			r26 = (r1 * (-0.10469736757103847))
			r33 = (r3 >= 0.20999999344348907)
			r34 = (r33 and 1.0 or 0.0)
			r33 = (r23 * 0)
			r23 = (r24 * 0)
			r24 = (r13 * 0)
			r13 = fma(r12, (-0.30000001192092896), 0.30000001192092896)
			r35 = fma(r12, (-1), 1)
			r36 = fma(r12, (-0.30000001192092896), 0.30000001192092896)
			r37 = (0.0 - r34)
			r38 = fma(r12, r37, r12)
			r37 = exp2(r26)
			r26 = fma(r33, 2.0, 0)
			r33 = fma(r23, 2.0, 0)
			r23 = fma(r24, 2.0, 0.087266460061073303)
			r24 = fma(r18, r38, r13)
			r18 = (r3 >= 0.44999998807907104)
			r13 = (r18 and 1.0 or 0.0)
			r18 = fma(r15, r38, r35)
			r15 = fma(r25, r38, r36)
			r25 = A.InitRotateAttr[1]
			r36 = A.InitRotateAttr[2]
			r38 = A.InitRotateAttr[3]
			r35 = (r28 * 0)
			r28 = (r3 >= 1)
			r3 = (r28 and 1.0 or 0.0)
			r28 = (0.0 - r13)
			r12 = fma(r34, r28, r34)
			r34 = (r19 + (-0.5))
			r19 = fma(r37, (-14.285715745420021), 14.285715745420021)
			r37 = (0.0 - r3)
			r28 = fma(r13, r37, r13)
			r13 = (r26 * r35)
			r37 = fma(r27, r12, r24)
			r24 = fma(r29, r12, r18)
			r29 = fma(r30, r12, r15)
			r30 = A.ScaleAttr[2]
			r15 = (r31 * 0)
			r31 = (r16 * 0)
			r16 = A.ScaleAttr[3]
			r12 = fma(r20, r28, r37)
			r37 = fma(r22, r28, r24)
			r22 = fma(r32, r28, r29)
			r32 = fma(r13, (-2.0), r26)
			r13 = A.LocalVecAttr[1]
			r26 = A.LocalVecAttr[2]
			r28 = A.LocalVecAttr[3]
			r29 = (r1 + D[2][4])
			r1 = (r33 * r15)
			r24 = (r23 * r31)
			r20 = (r31 * r38)
			r31 = (r35 * r25)
			r35 = (r15 * r36)
			r15 = fma(r1, (-2.0), r33)
			r33 = fma(r24, (-2.0), r23)
			r23 = fma(r20, (-2.0), r38)
			r38 = fma(r31, (-2.0), r25)
			r31 = fma(r35, (-2.0), r36)
			r35 = (r14 + (-0.5))
			r14 = (r21 + (-0.5))
			r21 = (r29 * (-0.20091268601874812))
			r36 = exp2(r21)
			r21 = fma((-7.1807064481004215), r36, 7.1807064481004215)
			r36 = (0.0 - r21)
			r21 = (r29 + r36)
			r36 = (r21 * 7.692307974459867)
			r21 = (r36 * 0)
			r36 = (r21 * 0)
			r25 = (r21 * (-1))
			r20 = (r21 * 0)
			r21 = (r29 * (-0.20091268601874812))
			r29 = exp2(r21)
			r21 = fma(r29, (-7.692307974459867), 7.692307974459867)
			r29 = fma(r34, 6.2831854820251465, r23)
			r34 = A.ScaleAttr[4]
			r23 = fma(r35, 0, r38)
			r38 = fma(r14, 0, r31)
			r31 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r35 = A.LocalPosAttr[3]
			r24 = fma(r3, 1, r12)
			r12 = fma(r3, 1, r37)
			r37 = fma(r3, 1, r22)
			r3 = fma(r33, r19, r29)
			r29 = fma(r32, r19, r23)
			r23 = fma(r15, r19, r38)
			r19 = fma(r21, r13, r36)
			r36 = (r17 * r24)
			r24 = (r37 * r16)
			r37 = fma(r21, r26, r25)
			K[12] = sin(r3)
			r26 = (r12 * r30)
			r30 = cos(r29)
			r12 = cos(r3)
			K[7] = (r24 * D[3][4])
			r24 = sin(r29)
			r29 = fma(r21, r28, r20)
			r28 = cos(r23)
			K[25] = (r36 * D[3][2])
			r36 = sin(r23)
			K[13] = (r26 * D[3][3])
			r26 = fma(r19, r34, r31)
			r19 = fma(r37, r34, r14)
			r14 = fma(r29, r34, r35)
			K[24] = (r12 * r30)
			r34 = (r30 * r28)
			r35 = (r24 * r36)
			K[29] = (r12 * r28)
			r29 = (r30 * r36)
			r30 = (r24 * r28)
			r28 = (r12 * r36)
			K[26] = fma(K[12], r34, r35)
			K[27] = (r12 * r24)
			r24 = (0.0 - r29)
			K[8] = fma(K[12], r30, r24)
			r24 = (0.0 - r30)
			r30 = fma(K[12], r29, r24)
			r29 = A.EmtMat0Attr[4]
			r24 = (r26 * r9)
			K[10] = (0.0 - r28)
			r28 = (r26 * r6)
			r6 = (r26 * r4)
			r26 = A.EmtMat1Attr[4]
			r4 = fma(K[12], r35, r34)
			K[30] = (0.0 - r30)
			r30 = fma(r19, r2, r6)
			r6 = A.EmtMat2Attr[4]
			r2 = fma(r19, r10, r24)
			K[28] = (0.0 - r4)
			r4 = fma(r19, r7, r28)
			r19 = fma(r14, r5, r30)
			r30 = fma(r14, r8, r4)
			K[11] = (r19 + r29)
			r29 = fma(r14, r11, r2)
			K[15] = (r30 + r26)
			K[20] = (r29 + r6)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-0.15000000596046448), r6)
			r6 = (K[7] * r7)
			r7 = (K[25] * r8)
			r8 = (K[13] * r5)
			r5 = (0.0 - r6)
			r9 = (K[12] * r5)
			r5 = (r6 * K[24])
			r10 = fma(r7, K[29], r9)
			r9 = fma(r7, K[26], r5)
			r5 = fma(r8, K[10], r10)
			r10 = (r6 * K[27])
			r11 = fma(r8, K[30], r9)
			r9 = (0.0 + r5)
			r5 = fma(r7, K[8], r10)
			r10 = (0.0 * r6)
			r6 = (0.0 + r11)
			r11 = (r9 * K[18])
			r12 = fma(r8, K[28], r5)
			r5 = fma(0.0, r7, r10)
			r7 = (r9 * K[9])
			r10 = fma(r6, K[22], r11)
			r11 = (0.0 + r12)
			r12 = (0.0 - r8)
			r8 = fma(0.0, r12, r5)
			r5 = fma(r6, K[17], r7)
			r7 = (r9 * K[23])
			r9 = fma(r11, K[16], r10)
			r10 = (r8 + 1.0)
			r8 = fma(r11, K[19], r5)
			r5 = fma(r6, K[14], r7)
			r7 = fma(K[11], r10, r9)
			r9 = fma(K[15], r10, r8)
			r8 = fma(r11, K[21], r5)
			r11 = (r7 * W[11][1])
			r5 = (r7 * W[10][1])
			r6 = (r7 * W[8][1])
			r12 = (r7 * W[9][1])
			r7 = fma(K[20], r10, r8)
			r8 = fma(r9, W[11][2], r11)
			r11 = fma(r9, W[10][2], r5)
			r5 = fma(r9, W[8][2], r6)
			r6 = fma(r9, W[9][2], r12)
			r12 = fma(r7, W[11][3], r8)
			r8 = fma(r7, W[10][3], r11)
			r11 = fma(r7, W[8][3], r5)
			r5 = fma(r7, W[9][3], r6)
			r6 = (r12 + W[11][4])
			r12 = (r8 + W[10][4])
			r8 = (r11 + W[8][4])
			r11 = (r5 + W[9][4])
			r2 = r8
			r4 = r11
			r1 = r12
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

