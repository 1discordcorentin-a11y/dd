-- oink.industries
-- lua source: lua/zarev/vp/za0209/ew0209_bullet__thunder_yellow_03.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[10][2], D[10][2], r4)
			r4 = sqrt(r2)
			r7 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r7)
			r9 = (r4 > 0.0)
			r4 = sqrt(r8)
			r10 = (r5 > 0.0)
			r5 = A.ScaleAttr[1]
			r11 = (r4 > 0.0)
			r4 = D[10][3]
			if r9 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = r2
			if (not r9) then
				r12 = 0
			end
			K[27] = r12
			if r10 then
				r2 = rsq(r7)
				r7 = r2
			else
				r7 = 0
			end
			r2 = mn(0.0, r6)
			r13 = r7
			if r11 then
				r14 = rsq(r8)
				r4 = r14
			end
			r14 = r4
			if r9 then
				r8 = (r12 * D[8][1])
				r15 = r8
			else
				r15 = 0
			end
			K[22] = r15
			if r9 then
				r15 = (r12 * D[9][1])
				r8 = r15
			else
				r8 = 0
			end
			K[29] = r8
			if r9 then
				r8 = (r12 * D[10][1])
				K[27] = r8
			end
			if (not r9) then
				K[29] = 0
			end
			if (not r9) then
				K[22] = 0
			end
			r9 = (r2 + (-0.0))
			r2 = clamp(r9, 0.0, 1.0)
			if r10 then
				r9 = (r7 * D[8][2])
				r8 = r9
			else
				r8 = 0
			end
			K[8] = r8
			if r10 then
				r8 = (r7 * D[9][2])
				r9 = r8
			else
				r9 = 0
			end
			K[10] = r9
			if r10 then
				r9 = (r7 * D[10][2])
				r13 = r9
			end
			K[26] = r13
			if (not r10) then
				K[26] = 0
			end
			if (not r10) then
				K[10] = 0
			end
			r13 = (r2 + r5)
			if r11 then
				r5 = (r4 * D[8][3])
				r2 = r5
			else
				r2 = 0
			end
			K[24] = r2
			if r11 then
				r2 = (r4 * D[9][3])
				r5 = r2
			else
				r5 = 0
			end
			K[21] = r5
			if r11 then
				r5 = (r4 * D[10][3])
				r14 = r5
			end
			K[20] = r14
			if (not r10) then
				K[8] = 0
			end
			if (not r11) then
				K[20] = 0
			end
			if (not r11) then
				K[21] = 0
			end
			if (not r11) then
				K[24] = 0
			end
			r11 = (1.0 / r3)
			r3 = (r1 * r11)
			r11 = (r6 * 2.0)
			r10 = floor(r11)
			r11 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r5 = (r10 > 0.0)
			r4 = (r5 and 1.0 or 0.0)
			r5 = (r10 < 0.0)
			r10 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r10)
			r10 = (r4 + r5)
			r4 = (r11 * 2.0)
			r5 = floor(r4)
			r4 = (r3 + 0)
			r2 = (r14 * 2.0)
			r9 = floor(r2)
			r2 = (r3 + (-0.10999999940395355))
			r7 = fma(r4, 1.3636361542812052, 1)
			r8 = fma(r4, 1.3636361542812052, 1)
			r12 = fma(r4, 1.3636361542812052, 1)
			r4 = fma(r2, 0.50000020696058101, 1.1499999761581421)
			r15 = (r3 >= 0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r3 >= 0.10999999940395355)
			r17 = (r15 and 1.0 or 0.0)
			r15 = fma(r2, 0.50000020696058101, 1.1499999761581421)
			r18 = fma(r2, 0.50000020696058101, 1.1499999761581421)
			r2 = (r5 > 0.0)
			r19 = (r2 and 1.0 or 0.0)
			r2 = (r3 + (-0.28999999165534973))
			r20 = (r5 < 0.0)
			r5 = (r20 and 1.0 or 0.0)
			r20 = fma(r16, (-1), 1)
			r21 = fma(r16, (-1), 1)
			r22 = (0.0 - r16)
			r23 = fma(r17, r22, r16)
			r22 = fma(r2, 0.056337973778741772, 1.2400000095367432)
			r24 = (r9 > 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(r2, 0.056337973778741772, 1.2400000095367432)
			r26 = (r9 < 0.0)
			r9 = (r26 and 1.0 or 0.0)
			r26 = fma(r2, 0.056337973778741772, 1.2400000095367432)
			r2 = fma(r7, r23, r21)
			r7 = fma(r16, (-1), 1)
			r16 = (0.0 - r9)
			r9 = (r25 + r16)
			r25 = (r6 + r11)
			r16 = (r11 + r14)
			r21 = (r6 + r14)
			r27 = (r3 >= 0.28999999165534973)
			r28 = (r27 and 1.0 or 0.0)
			r27 = (0.0 - r5)
			r5 = (r19 + r27)
			r19 = fma(r25, 0.5, (-0.5))
			r25 = fma(r16, 0.5, (-0.5))
			r16 = fma(r21, 0.5, (-0.5))
			r21 = (0.0 - r28)
			r27 = fma(r17, r21, r17)
			r21 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = (r19 * 0)
			r19 = (r25 * 0)
			r25 = (r16 * 0)
			r16 = fma(r8, r23, r7)
			r8 = (r10 * 0)
			r10 = (r3 >= 1)
			r3 = (r10 and 1.0 or 0.0)
			r10 = fma(r30, 2.0, 0)
			r30 = fma(r19, 2.0, 0)
			r19 = fma(r25, 2.0, 0)
			r25 = fma(r15, r27, r16)
			r16 = fma(r12, r23, r20)
			r12 = (r5 * 0)
			r5 = (r9 * 0)
			r9 = fma(r4, r27, r2)
			r2 = (r19 * r8)
			r4 = (0.0 - r3)
			r20 = fma(r28, r4, r28)
			r4 = fma(r18, r27, r16)
			r27 = (r14 + (-0.5))
			r14 = fma(r2, (-2.0), r19)
			r19 = fma(r20, r22, r9)
			r22 = (r12 * r21)
			r9 = (r8 * r29)
			r8 = (r5 * r17)
			r2 = fma(r20, r24, r25)
			r24 = A.ScaleAttr[2]
			r25 = fma(r20, r26, r4)
			r26 = (r10 * r12)
			r12 = fma(r22, (-2.0), r21)
			r22 = fma(r9, (-2.0), r29)
			r29 = fma(r8, (-2.0), r17)
			r8 = (r6 + (-0.5))
			r6 = (r30 * r5)
			r5 = fma(r27, 0.17453292012214661, r22)
			r27 = (r11 + (-0.5))
			r11 = fma(r26, (-2.0), r10)
			r10 = fma(r8, 0.17453292012214661, r12)
			r12 = fma(r6, (-2.0), r30)
			r30 = A.ScaleAttr[3]
			r6 = fma(r14, r1, r5)
			r14 = A.ScaleAttr[4]
			r5 = fma(r27, 6.2831854820251465, r29)
			r29 = fma(r11, r1, r10)
			r11 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r27 = A.LocalVecAttr[3]
			r8 = fma(r3, 1.2799999713897705, r2)
			r2 = fma(r3, 1.2799999713897705, r19)
			r19 = (r1 + D[2][4])
			r26 = fma(r12, r1, r5)
			r12 = fma(r3, 1.2799999713897705, r25)
			r25 = (r8 * r24)
			r24 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r3 = A.LocalPosAttr[3]
			r5 = sin(r6)
			r1 = cos(r6)
			r6 = (r19 * r19)
			r22 = sin(r29)
			r17 = cos(r29)
			K[15] = (r25 * D[3][3])
			K[16] = sin(r26)
			r25 = (r13 * r2)
			r13 = (r6 * 0)
			r6 = (r12 * r30)
			r30 = cos(r26)
			K[30] = (r25 * D[3][2])
			r25 = (r13 * 0.5)
			r26 = (r25 * 0)
			r25 = (r22 * r1)
			r12 = (r5 * r17)
			r2 = (r13 * 0.5)
			r29 = (r2 * (-1))
			r2 = (r1 * r17)
			r9 = (r5 * r22)
			r21 = (r13 * 0.5)
			r13 = (r21 * 0)
			r21 = (0.0 - r12)
			K[28] = fma(K[16], r25, r21)
			K[9] = (r6 * D[3][4])
			K[14] = (r1 * r30)
			K[25] = fma(K[16], r9, r2)
			r1 = fma(r19, r11, r26)
			K[11] = (r22 * r30)
			K[12] = fma(K[16], r2, r9)
			K[13] = (r5 * r30)
			r5 = fma(r19, r10, r29)
			r10 = (0.0 - r25)
			K[18] = fma(K[16], r12, r10)
			r10 = fma(r1, r14, r24)
			r24 = fma(r19, r27, r13)
			K[7] = (r17 * r30)
			r30 = fma(r5, r14, r8)
			r8 = (r10 * D[4][1])
			r5 = fma(r24, r14, r3)
			r24 = (r10 * D[6][1])
			r3 = (r10 * D[5][1])
			r10 = fma(r30, D[4][2], r8)
			r8 = fma(r30, D[5][2], r3)
			r3 = fma(r5, D[4][3], r10)
			r10 = fma(r30, D[6][2], r24)
			r30 = fma(r5, D[5][3], r8)
			K[23] = (r3 + D[4][4])
			r3 = fma(r5, D[6][3], r10)
			K[19] = (r30 + D[5][4])
			K[17] = (r3 + D[6][4])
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
			r5 = (K[15] * r8)
			r8 = (K[30] * r6)
			r6 = (r5 * K[28])
			r9 = (K[9] * r7)
			r7 = (r5 * K[25])
			r10 = fma(r8, K[14], r6)
			r6 = (r5 * K[11])
			r11 = fma(r8, K[13], r7)
			r7 = fma(K[12], r9, r10)
			r10 = (0.0 - r8)
			r12 = fma(K[16], r10, r6)
			r6 = fma(K[18], r9, r11)
			r11 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(K[7], r9, r12)
			r12 = (0.0 + r6)
			r6 = (r11 * K[22])
			r10 = fma(0.0, r8, r7)
			r7 = (r11 * K[29])
			r8 = (0.0 + r5)
			r5 = fma(r12, K[8], r6)
			r6 = fma(0.0, r9, r10)
			r9 = (r11 * K[27])
			r11 = fma(r12, K[10], r7)
			r7 = fma(r8, K[24], r5)
			r5 = (r6 + 1.0)
			r6 = fma(r12, K[26], r9)
			r12 = fma(r8, K[21], r11)
			r11 = fma(K[23], r5, r7)
			r7 = fma(r8, K[20], r6)
			r6 = fma(K[19], r5, r12)
			r12 = (r11 * W[11][1])
			r8 = (r11 * W[9][1])
			r9 = (r11 * W[10][1])
			r10 = (r11 * W[8][1])
			r11 = fma(K[17], r5, r7)
			r7 = fma(r6, W[11][2], r12)
			r12 = fma(r6, W[9][2], r8)
			r8 = fma(r6, W[10][2], r9)
			r9 = fma(r6, W[8][2], r10)
			r10 = fma(r11, W[11][3], r7)
			r7 = fma(r11, W[9][3], r12)
			r12 = fma(r11, W[10][3], r8)
			r8 = fma(r11, W[8][3], r9)
			r9 = (r10 + W[11][4])
			r10 = (r7 + W[9][4])
			r7 = (r12 + W[10][4])
			r12 = (r8 + W[8][4])
			r3 = r12
			r4 = r10
			r1 = r7
			r2 = r9
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

