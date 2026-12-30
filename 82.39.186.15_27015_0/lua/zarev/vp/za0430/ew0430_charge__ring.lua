-- oink.industries
-- lua source: lua/zarev/vp/za0430/ew0430_charge__ring.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r4 + r5)
			r8 = (r5 + r2)
			r9 = (r4 + r2)
			r10 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = (r4 * 2.0)
			r11 = floor(r9)
			r9 = (r3 + (-0.2800000011920929))
			r12 = (r5 * 2.0)
			r13 = floor(r12)
			r12 = (r2 * 2.0)
			r14 = floor(r12)
			r12 = (r3 + 0)
			r15 = (r11 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r11 > 0.0)
			r11 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.69999998807907104))
			r17 = (0.0 - r16)
			r16 = (r17 + r11)
			r11 = (r13 < 0.0)
			r17 = (r11 and 1.0 or 0.0)
			r11 = fma((-1.1428571124466098), r12, 1)
			r18 = (r13 > 0.0)
			r13 = (r18 and 1.0 or 0.0)
			r18 = fma((-1.1428571124466098), r12, 1)
			r19 = fma((-1.1428571124466098), r12, 1)
			r12 = fma((-0.26666665010982155), r15, 0.079999998211860657)
			r20 = fma((-0.26666665010982155), r15, 0.079999998211860657)
			r21 = fma((-0.26666665010982155), r15, 0.079999998211860657)
			r15 = (r3 + (-0.43999999761581421))
			r22 = fma((-2.5625000349245974), r9, 0.68000000715255737)
			r23 = fma((-2.5625000349245974), r9, 0.68000000715255737)
			r24 = fma((-2.5625000349245974), r9, 0.68000000715255737)
			r9 = (r14 < 0.0)
			r25 = (r9 and 1.0 or 0.0)
			r9 = (r14 > 0.0)
			r14 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r17)
			r17 = (r9 + r13)
			r9 = (r3 >= 0)
			r13 = (r9 and 1.0 or 0.0)
			r9 = fma(r15, (-0.73076930571590226), 0.27000001072883606)
			r26 = (r3 >= 0.2800000011920929)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(r15, (-0.73076930571590226), 0.27000001072883606)
			r28 = fma(r15, (-0.73076930571590226), 0.27000001072883606)
			r15 = (0.0 - r25)
			r25 = (r15 + r14)
			r14 = fma(r13, (-1), 1)
			r15 = fma(r13, (-1), 1)
			r29 = (r1 * (-0.058893721300315914))
			r1 = (r10 * 0)
			r10 = (r7 * 0)
			r7 = fma(r13, (-1), 1)
			r30 = (0.0 - r27)
			r31 = fma(r13, r30, r13)
			r30 = (r8 * 0)
			r8 = fma(r1, 2.0, 0)
			r1 = fma(r10, 2.0, 0)
			r10 = (r3 >= 0.43999999761581421)
			r13 = (r10 and 1.0 or 0.0)
			r10 = fma(r11, r31, r7)
			r11 = fma(r30, 2.0, 0.087266460061073303)
			r30 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r32 = A.InitRotateAttr[3]
			r33 = fma(r18, r31, r14)
			r18 = fma(r19, r31, r15)
			r19 = (r17 * 0)
			r17 = (0.0 - r13)
			r31 = fma(r27, r17, r27)
			r27 = (r16 * 0)
			r16 = (r3 >= 0.69999998807907104)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r25 * 0)
			r25 = (r8 * r19)
			r15 = exp2(r29)
			r29 = fma(r24, r31, r18)
			r18 = (0.0 - r17)
			r24 = fma(r13, r18, r13)
			r13 = fma(r22, r31, r10)
			r22 = fma(r23, r31, r33)
			r33 = fma(r25, (-2.0), r8)
			r25 = fma(r28, r24, r29)
			r29 = fma(r9, r24, r13)
			r9 = fma(r26, r24, r22)
			r26 = (r11 * r27)
			r22 = (r1 * r16)
			r24 = (r3 >= 1)
			r3 = (r24 and 1.0 or 0.0)
			r24 = A.ScaleAttr[2]
			r13 = (r27 * r32)
			r27 = (r19 * r30)
			r19 = (r16 * r7)
			r16 = fma(r26, (-2.0), r11)
			r26 = fma(r22, (-2.0), r1)
			r1 = A.ScaleAttr[3]
			r22 = (0.0 - r3)
			r11 = fma(r17, r22, r17)
			r22 = fma(r13, (-2.0), r32)
			r32 = fma(r27, (-2.0), r30)
			r30 = fma(r19, (-2.0), r7)
			r19 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = fma(r12, r11, r29)
			r29 = fma(r20, r11, r9)
			r9 = fma(r15, (-24.99998658896212), 24.99998658896212)
			r15 = fma(r19, 6.2831854820251465, r22)
			r22 = fma(r2, 6.2831854820251465, r32)
			r32 = fma(r4, 6.2831854820251465, r30)
			r4 = fma(r3, 0, r5)
			r5 = fma(r21, r11, r25)
			r25 = fma(r3, 0, r29)
			r29 = fma(r16, r9, r15)
			r16 = fma(r33, r9, r22)
			r33 = fma(r26, r9, r32)
			r26 = (r6 * r4)
			r4 = fma(r3, 0, r5)
			r3 = (r25 * r24)
			r24 = cos(r29)
			K[14] = (r26 * D[3][2])
			r26 = sin(r29)
			r29 = cos(r16)
			r25 = (r4 * r1)
			r1 = sin(r16)
			K[18] = (r3 * D[3][3])
			r3 = cos(r33)
			r16 = sin(r33)
			r33 = A.LocalPosAttr[1]
			r4 = A.LocalPosAttr[2]
			r5 = A.LocalPosAttr[3]
			K[11] = (r25 * D[3][4])
			r25 = A.EmtMat0Attr[1]
			r6 = A.EmtMat0Attr[2]
			r32 = A.EmtMat0Attr[3]
			r9 = A.EmtMat0Attr[4]
			r22 = A.EmtMat2Attr[1]
			r15 = A.EmtMat2Attr[2]
			r21 = A.EmtMat2Attr[3]
			r11 = A.EmtMat2Attr[4]
			K[21] = (r24 * r1)
			r30 = A.EmtMat1Attr[1]
			r2 = A.EmtMat1Attr[2]
			r19 = A.EmtMat1Attr[3]
			r20 = A.EmtMat1Attr[4]
			r12 = (r29 * r3)
			r7 = (r1 * r3)
			K[8] = (r24 * r3)
			K[7] = (r24 * r29)
			r3 = (r1 * r16)
			K[20] = (0.0 - r26)
			r1 = (r29 * r16)
			K[17] = (r24 * r16)
			K[15] = fma(r26, r12, r3)
			r16 = (0.0 - r1)
			K[13] = fma(r26, r7, r16)
			r16 = (0.0 - r7)
			K[10] = fma(r26, r1, r16)
			K[9] = fma(r26, r3, r12)
			r26 = (r33 * r25)
			r25 = (r33 * r22)
			r22 = (r33 * r30)
			r30 = fma(r4, r6, r26)
			r6 = fma(r4, r2, r22)
			r22 = fma(r5, r32, r30)
			r32 = fma(r4, r15, r25)
			r15 = fma(r5, r19, r6)
			K[19] = (r22 + r9)
			r9 = fma(r5, r21, r32)
			K[12] = (r15 + r20)
			K[16] = (r9 + r11)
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[14] * r8)
			r8 = (K[18] * r5)
			r5 = (K[11] * r7)
			r7 = (r8 * K[20])
			r9 = (r8 * K[7])
			r10 = fma(r6, K[8], r7)
			r7 = (r8 * K[21])
			r8 = fma(r6, K[15], r9)
			r9 = fma(K[17], r5, r10)
			r10 = fma(r6, K[13], r7)
			r7 = fma(K[10], r5, r8)
			r8 = (r9 * W[12][1])
			r6 = fma(K[9], r5, r10)
			r5 = (r9 * W[13][1])
			r10 = (r9 * W[14][1])
			r9 = fma(r7, W[12][2], r8)
			r8 = fma(r7, W[13][2], r5)
			r5 = fma(r7, W[14][2], r10)
			r7 = fma(r6, W[12][3], r9)
			r9 = fma(r6, W[13][3], r8)
			r8 = fma(r6, W[14][3], r5)
			r5 = (r7 + W[12][4])
			r7 = (r9 + W[13][4])
			r9 = (K[19] + r5)
			r5 = (r8 + W[14][4])
			r8 = (K[12] + r7)
			r7 = (r9 * W[0][1])
			r6 = (K[16] + r5)
			r5 = (r9 * W[1][1])
			r10 = (r9 * W[2][1])
			r11 = (r9 * W[9][1])
			r12 = (r9 * W[8][1])
			r13 = fma(r8, W[0][2], r7)
			r7 = fma(r8, W[1][2], r5)
			r5 = fma(r8, W[2][2], r10)
			r10 = (r9 * W[3][1])
			r14 = fma(r6, W[0][3], r13)
			r13 = fma(r8, W[9][2], r11)
			r11 = fma(r6, W[1][3], r7)
			r7 = fma(r6, W[2][3], r5)
			r5 = fma(r8, W[3][2], r10)
			r10 = (r14 + W[0][4])
			r14 = fma(r8, W[8][2], r12)
			r12 = (r11 + W[1][4])
			r11 = (r7 + W[2][4])
			r7 = fma(r6, W[3][3], r5)
			r5 = (r10 * W[7][1])
			r15 = (r10 * W[6][1])
			r10 = fma(r6, W[9][3], r13)
			r13 = (r11 + 0.5)
			r11 = fma(r6, W[8][3], r14)
			r14 = (r7 + W[3][4])
			r7 = fma(r12, W[7][2], r5)
			r5 = fma(r12, W[6][2], r15)
			r15 = (r9 * W[11][1])
			r9 = (r10 + W[9][4])
			r10 = fma(r13, W[7][3], r7)
			r7 = fma(r13, W[6][3], r5)
			r13 = fma(r8, W[11][2], r15)
			r15 = (r11 + W[8][4])
			r11 = fma(r14, W[7][4], r10)
			r10 = fma(r14, W[6][4], r7)
			r14 = (1.0 / r11)
			r11 = fma(r6, W[11][3], r13)
			r13 = (r11 + W[11][4])
			r11 = (r10 * r14)
			r10 = (r11 * r13)
			r3 = r15
			r2 = r9
			r1 = r10
			r4 = r13
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

