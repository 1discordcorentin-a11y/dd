-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_end__happa_lit.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local sin = H.sin
local sqrt = H.sqrt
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
			r5 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r8 = A.EmtMat1Attr[1]
			r9 = A.EmtMat1Attr[2]
			r10 = A.EmtMat1Attr[3]
			r11 = A.EmtMat1Attr[4]
			r12 = A.EmtMat2Attr[1]
			r13 = A.EmtMat2Attr[2]
			r14 = A.EmtMat2Attr[3]
			r15 = A.EmtMat2Attr[4]
			r16 = (r3 + (-0.63999998569488525))
			r17 = A.EmtMat0Attr[1]
			r18 = A.EmtMat0Attr[2]
			r19 = A.EmtMat0Attr[3]
			r20 = A.EmtMat0Attr[4]
			r21 = A.RandomAttr[2]
			r22 = A.RandomAttr[3]
			r23 = (r3 >= 0.85000002384185791)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r5 * r8)
			r8 = (r5 * r12)
			r12 = fma(r2, r9, r23)
			r23 = (r5 * r17)
			r17 = fma(r2, r13, r8)
			r8 = (r4 + r21)
			r13 = fma(r7, r10, r12)
			r12 = fma(r2, r18, r23)
			r23 = fma(r7, r14, r17)
			r17 = fma(r8, 0.5, (-0.5))
			r8 = fma(r7, r19, r12)
			r7 = (r21 + r22)
			r12 = (r4 + r22)
			r19 = (r4 * 2.0)
			r14 = floor(r19)
			r19 = fma(r7, 0.5, (-0.5))
			r7 = fma(r12, 0.5, (-0.5))
			r12 = (r3 + (-0.10000000149011612))
			r18 = (r14 < 0.0)
			r2 = (r18 and 1.0 or 0.0)
			r18 = (r14 > 0.0)
			r14 = (r18 and 1.0 or 0.0)
			r18 = (r22 * 2.0)
			r10 = fma(0, r12, 1)
			r5 = fma(0, r12, 1)
			r9 = fma(0, r12, 1)
			r12 = floor(r18)
			r18 = (r21 * 2.0)
			r25 = floor(r18)
			r18 = (0.0 - r2)
			r2 = (r18 + r14)
			r18 = (r3 + 0)
			r14 = (r3 + (-0.85000002384185791))
			K[11] = (r23 + r15)
			K[7] = (r8 + r20)
			r8 = fma(9.9999998509883898, r18, 0)
			r20 = (r12 < 0.0)
			r15 = (r20 and 1.0 or 0.0)
			r20 = fma(9.9999998509883898, r18, 0)
			r23 = fma(9.9999998509883898, r18, 0)
			r18 = fma(r14, (-5.8000009536744681), 0.87000000476837158)
			r26 = fma(r14, (-5.8000009536744681), 0.87000000476837158)
			r27 = fma(r14, (-5.8000009536744681), 0.87000000476837158)
			r14 = (r12 > 0.0)
			r12 = (r14 and 1.0 or 0.0)
			K[15] = (r13 + r11)
			r11 = (r25 < 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = fma(r16, (-0.61904748388971886), 1)
			r14 = (r3 >= 0)
			r28 = (r14 and 1.0 or 0.0)
			r14 = fma(r16, (-0.61904748388971886), 1)
			r29 = (r25 > 0.0)
			r25 = (r29 and 1.0 or 0.0)
			r29 = (0.0 - r15)
			r15 = (r29 + r12)
			r12 = (r3 >= 0.10000000149011612)
			r29 = (r12 and 1.0 or 0.0)
			r12 = fma(r16, (-0.61904748388971886), 1)
			r16 = fma(r28, 0, 0)
			r30 = (0.0 - r13)
			r13 = (r30 + r25)
			r25 = fma(r28, 0, 0)
			r30 = fma(r28, 0, 0)
			r31 = (0.0 - r29)
			r32 = fma(r28, r31, r28)
			r28 = (r17 * 0.17453292012214661)
			r17 = (r19 * 0.34906584024429321)
			r19 = (r7 * 0.17453292012214661)
			r7 = fma(r8, r32, r25)
			r25 = fma(r23, r32, r30)
			r30 = fma(r28, 2.0, 0)
			r28 = fma(r17, 2.0, 0)
			r17 = fma(r19, 2.0, 0)
			r19 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r8 = A.InitRotateAttr[3]
			r31 = (r3 >= 0.63999998569488525)
			r33 = (r31 and 1.0 or 0.0)
			r31 = (r15 * 0)
			r15 = fma(r20, r32, r16)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r33)
			r32 = fma(r29, r16, r29)
			r29 = (r13 * 0)
			r13 = (0.0 - r24)
			r16 = fma(r33, r13, r33)
			r33 = (0.0 - r3)
			r13 = fma(r24, r33, r24)
			r33 = fma(r9, r32, r25)
			r9 = (r30 * r29)
			r25 = (r28 * r31)
			r24 = fma(r10, r32, r7)
			r7 = (r2 * 0)
			r2 = fma(r5, r32, r15)
			r32 = (0.0 - W[17][2])
			r5 = (K[15] + r32)
			r32 = fma(r9, (-2.0), r30)
			r9 = (0.0 - W[17][1])
			r30 = (K[7] + r9)
			r9 = fma(r16, r11, r24)
			r11 = (r17 * r7)
			r24 = (r29 * r19)
			r29 = (r31 * r23)
			r31 = (r7 * r8)
			r7 = fma(r16, r14, r2)
			r2 = fma(r16, r12, r33)
			r33 = (r30 * r30)
			r30 = fma(r24, (-2.0), r19)
			r24 = A.ScaleAttr[2]
			r19 = fma(r29, (-2.0), r23)
			r23 = (r4 + (-0.5))
			r4 = fma(r31, (-2.0), r8)
			r8 = (r22 + (-0.5))
			r22 = (r21 + (-0.5))
			r21 = fma(r26, r13, r7)
			r7 = fma(r25, (-2.0), r28)
			r28 = fma(r23, 6.2831854820251465, r30)
			r30 = A.ScaleAttr[3]
			r23 = fma(r11, (-2.0), r17)
			r17 = fma(r8, 6.2831854820251465, r4)
			r8 = fma(r22, 6.2831854820251465, r19)
			r22 = fma(r18, r13, r9)
			r9 = fma(r3, 0, r21)
			r21 = fma(r27, r13, r2)
			r27 = fma(r5, r5, r33)
			r33 = (0.0 - W[17][3])
			r5 = (K[11] + r33)
			r33 = fma(r23, r1, r17)
			r17 = fma(r32, r1, r28)
			r28 = fma(r7, r1, r8)
			r7 = fma(r3, 0, r22)
			r22 = fma(r3, 0, r21)
			r3 = fma(r5, r5, r27)
			r5 = sqrt(r3)
			r3 = (r9 * r24)
			r9 = (r6 * r7)
			r7 = cos(r33)
			K[16] = sin(r33)
			r33 = cos(r17)
			K[21] = (r3 * D[3][3])
			r3 = sin(r17)
			r17 = (r22 * r30)
			r30 = cos(r28)
			K[10] = (r9 * D[3][2])
			r9 = sin(r28)
			r28 = mx(r5, 10)
			K[12] = (r17 * D[3][4])
			K[20] = (r28 * 0.10000000000000001)
			K[19] = (r7 * r33)
			r28 = (r33 * r30)
			K[14] = (r7 * r30)
			r17 = (r3 * r9)
			r5 = (r3 * r30)
			r30 = (r33 * r9)
			K[8] = (r7 * r3)
			K[9] = (r7 * r9)
			K[22] = fma(K[16], r28, r17)
			r9 = (0.0 - r30)
			K[18] = fma(K[16], r5, r9)
			r9 = (0.0 - r5)
			K[17] = fma(K[16], r30, r9)
			K[13] = fma(K[16], r17, r28)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[21] * r5)
			r5 = (K[10] * r8)
			r8 = (K[12] * r7)
			r7 = (0.0 - r6)
			r9 = (K[16] * r7)
			r7 = (K[19] * r6)
			r10 = fma(K[14], r5, r9)
			r9 = (K[8] * r6)
			r6 = fma(K[22], r5, r7)
			r7 = fma(K[9], r8, r10)
			r10 = fma(K[18], r5, r9)
			r5 = fma(K[17], r8, r6)
			r6 = (r7 * W[12][1])
			r9 = fma(K[13], r8, r10)
			r8 = fma(r5, W[12][2], r6)
			r6 = (r7 * W[13][1])
			r10 = (r7 * W[14][1])
			r7 = fma(r5, W[13][2], r6)
			r6 = fma(r9, W[12][3], r8)
			r8 = fma(r5, W[14][2], r10)
			r10 = fma(r9, W[13][3], r7)
			r7 = (r6 + W[12][4])
			r6 = fma(r9, W[14][3], r8)
			r8 = (r10 + W[13][4])
			r10 = fma(r7, K[20], K[7])
			r7 = fma(r8, K[20], K[15])
			r8 = (r6 + W[14][4])
			r6 = (r10 * W[11][1])
			r9 = (r10 * W[10][1])
			r5 = (r10 * W[8][1])
			r11 = (r10 * W[9][1])
			r10 = fma(r8, K[20], K[11])
			r8 = fma(r7, W[11][2], r6)
			r6 = fma(r7, W[10][2], r9)
			r9 = fma(r7, W[8][2], r5)
			r5 = fma(r7, W[9][2], r11)
			r7 = fma(r10, W[11][3], r8)
			r8 = fma(r10, W[10][3], r6)
			r6 = fma(r10, W[8][3], r9)
			r9 = fma(r10, W[9][3], r5)
			r10 = (r7 + W[11][4])
			r7 = (r8 + W[10][4])
			r8 = (r6 + W[8][4])
			r6 = (r9 + W[9][4])
			r3 = r8
			r4 = r6
			r1 = r7
			r2 = r10
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

