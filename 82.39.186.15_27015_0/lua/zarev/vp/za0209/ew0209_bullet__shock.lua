-- oink.industries
-- lua source: lua/zarev/vp/za0209/ew0209_bullet__shock.lua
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = (D[8][1] * D[8][1])
			r9 = mn(0.0, r2)
			r10 = (r2 + r3)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = (r3 + r4)
			r12 = (r2 + r4)
			r13 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = fma(r12, 0.5, (-0.5))
			r12 = (r7 * 1)
			r7 = (D[9][1] * D[9][1])
			r14 = (r3 * 2.0)
			r15 = (r6 * 1)
			r6 = floor(r14)
			r14 = fma(D[9][2], D[9][2], r7)
			r7 = fma(D[8][2], D[8][2], r8)
			r8 = (D[10][1] * D[10][1])
			r16 = fma(D[8][3], D[8][3], r7)
			r7 = (r2 * 2.0)
			r17 = (r6 > 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = floor(r7)
			r7 = (r9 + r5)
			r5 = (r6 < 0.0)
			r6 = (r5 and 1.0 or 0.0)
			r5 = sqrt(r16)
			r9 = fma(D[10][2], D[10][2], r8)
			K[24] = (r15 * D[3][3])
			r15 = (r4 * 2.0)
			r8 = fma(D[9][3], D[9][3], r14)
			r14 = floor(r15)
			r15 = (0.0 - r6)
			r6 = (r15 + r18)
			r18 = (r17 < 0.0)
			r15 = (r18 and 1.0 or 0.0)
			r18 = (r13 * 0)
			r13 = (r17 > 0.0)
			r17 = (r13 and 1.0 or 0.0)
			r13 = fma(D[10][3], D[10][3], r9)
			r9 = (r6 * 0)
			r6 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r21 = (r11 * 0)
			r11 = (r14 < 0.0)
			r22 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r15)
			r15 = (r11 + r17)
			r11 = (r14 > 0.0)
			r14 = (r11 and 1.0 or 0.0)
			r11 = r8
			r17 = r16
			r23 = sqrt(r8)
			r24 = (0.0 - r22)
			r22 = (r24 + r14)
			r24 = (r10 * 0)
			r10 = fma(r18, 2.0, 0)
			r18 = fma(r21, 2.0, 0)
			r21 = (r15 * 0)
			r15 = (r5 > 0.0)
			r5 = fma(r24, 2.0, 0)
			r24 = (r10 * r9)
			r14 = (r4 + (-0.5))
			r4 = (r18 * r21)
			r25 = (r9 * r6)
			r9 = (r22 * 0)
			r22 = A.ScaleAttr[4]
			r26 = (r21 * r20)
			K[18] = (r23 > 0.0)
			r23 = fma(r24, (-2.0), r10)
			r10 = A.LocalVecAttr[1]
			r24 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r27 = fma(r4, (-2.0), r18)
			r4 = fma(r25, (-2.0), r6)
			r6 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r18 = A.LocalPosAttr[3]
			r28 = (r1 + D[2][4])
			r29 = (r9 * r19)
			r30 = fma(r26, (-2.0), r20)
			r26 = (r2 + (-0.5))
			r2 = (r5 * r9)
			r9 = fma(r29, (-2.0), r19)
			r29 = (r3 + (-0.5))
			r3 = fma(r26, 0, r4)
			K[32] = (r12 * D[3][4])
			r12 = fma(r14, 6.2831854820251465, r30)
			r30 = fma(r2, (-2.0), r5)
			r5 = fma(r29, 0, r9)
			r29 = fma(r23, r1, r3)
			r3 = fma(r27, r1, r12)
			r12 = ((-0.074000599547213899) * r28)
			r27 = exp2(r12)
			r12 = fma((-19.495720694526682), r27, 19.495720694526682)
			r27 = (0.0 - r12)
			r12 = (r27 + r28)
			r27 = (r12 * 19.999995231629555)
			r12 = (r27 * 0)
			r27 = (r12 * 0)
			r23 = (r12 * (-1))
			r9 = (r12 * 0)
			r12 = r27
			r2 = ((-0.074000599547213899) * r28)
			r28 = exp2(r2)
			r2 = fma(r28, (-19.999995231629555), 19.999995231629555)
			r28 = fma(r30, r1, r5)
			r30 = sqrt(r13)
			if K[18] then
				r5 = rsq(r8)
				r11 = r5
			end
			r5 = (r7 * 1)
			r7 = sin(r29)
			r8 = cos(r29)
			r29 = fma(r2, r10, r27)
			r27 = r11
			r11 = r8
			if r15 then
				r10 = rsq(r16)
				r12 = r10
			end
			r10 = cos(r3)
			r16 = fma(r2, r24, r23)
			r24 = sin(r3)
			if (not r15) then
				r17 = 0
			end
			K[9] = sin(r28)
			K[30] = (r5 * D[3][2])
			r5 = cos(r28)
			K[28] = r17
			r17 = K[9]
			if (not K[18]) then
				r27 = 0
			end
			r28 = fma(r29, r22, r6)
			r6 = fma(r2, r21, r9)
			r2 = fma(r16, r22, r25)
			K[21] = (r30 > 0.0)
			r30 = (r28 * D[5][1])
			r16 = fma(r6, r22, r18)
			r18 = (r7 * r10)
			r22 = (r24 * r8)
			r6 = (r7 * r24)
			r25 = (r8 * r10)
			r9 = fma(r2, D[5][2], r30)
			K[20] = (r10 * r5)
			r10 = (r28 * D[6][1])
			r30 = (0.0 - r22)
			K[8] = fma(K[9], r18, r30)
			r30 = (r28 * D[4][1])
			K[10] = fma(K[9], r6, r25)
			K[11] = (r7 * r5)
			K[12] = (r24 * r5)
			K[29] = fma(K[9], r25, r6)
			r25 = r6
			K[17] = r27
			if K[21] then
				r6 = rsq(r13)
				r25 = r6
			end
			r6 = fma(r2, D[6][2], r10)
			r10 = fma(r2, D[4][2], r30)
			r2 = (0.0 - r18)
			K[25] = fma(K[9], r22, r2)
			K[27] = (r8 * r5)
			if r15 then
				r8 = (r12 * D[8][1])
				K[28] = r8
			end
			r8 = K[28]
			if K[18] then
				K[15] = (r27 * D[8][2])
			end
			if r15 then
				r5 = (r12 * D[9][1])
				r17 = r5
			end
			K[23] = r17
			if (not r15) then
				K[23] = 0
			end
			r17 = K[23]
			if r15 then
				r5 = (r12 * D[10][1])
				r11 = r5
			end
			K[26] = r11
			if K[18] then
				K[31] = (r27 * D[9][2])
			end
			if K[21] then
				r11 = (r25 * D[8][3])
				r8 = r11
			end
			K[22] = r8
			if (not r15) then
				K[26] = 0
			end
			if (not K[21]) then
				K[22] = 0
			end
			r15 = fma(r16, D[4][3], r10)
			if K[18] then
				r10 = (r27 * D[10][2])
				K[17] = r10
			end
			if K[21] then
				K[16] = (r25 * D[9][3])
			end
			r10 = fma(r16, D[5][3], r9)
			K[7] = (r15 + D[4][4])
			if K[21] then
				r15 = (r25 * D[10][3])
				r17 = r15
			end
			K[19] = r17
			if (not K[21]) then
				K[19] = 0
			end
			K[13] = (r10 + D[5][4])
			r10 = fma(r16, D[6][3], r6)
			K[14] = (r10 + D[6][4])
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
			r5 = (K[24] * r8)
			r8 = (K[32] * r7)
			r7 = r8
			r9 = (K[30] * r6)
			r6 = r9
			r10 = (r5 * K[8])
			r11 = (r5 * K[10])
			r12 = (r5 * K[11])
			r13 = fma(r9, K[20], r10)
			r10 = fma(r9, K[12], r11)
			r14 = (0.0 * r5)
			r5 = (0.0 - r9)
			r15 = fma(K[9], r5, r12)
			r12 = r11
			r11 = fma(K[29], r8, r13)
			r13 = fma(K[25], r8, r10)
			r10 = fma(0.0, r9, r14)
			if K[18] then
				r6 = K[15]
			end
			r9 = (0.0 + r11)
			r11 = r6
			if (not K[18]) then
				r11 = 0
			end
			r6 = (0.0 + r13)
			r13 = fma(K[27], r8, r15)
			r15 = (r9 * K[28])
			if K[18] then
				r12 = K[31]
			end
			r14 = r12
			if (not K[18]) then
				r14 = 0
			end
			r12 = fma(r6, r11, r15)
			r11 = (r9 * K[23])
			r15 = (0.0 + r13)
			r13 = (r9 * K[26])
			r9 = fma(0.0, r8, r10)
			r8 = fma(r6, r14, r11)
			r11 = fma(r15, K[22], r12)
			if K[21] then
				r7 = K[16]
			end
			r12 = r7
			if (not K[21]) then
				r12 = 0
			end
			r7 = (r9 + 1.0)
			r9 = fma(r6, K[17], r13)
			r13 = fma(r15, r12, r8)
			r8 = fma(K[7], r7, r11)
			r11 = fma(r15, K[19], r9)
			r15 = fma(K[13], r7, r13)
			r13 = (r8 * W[11][1])
			r9 = (r8 * W[9][1])
			r12 = (r8 * W[8][1])
			r6 = (r8 * W[10][1])
			r8 = fma(K[14], r7, r11)
			r11 = fma(r15, W[11][2], r13)
			r13 = fma(r15, W[9][2], r9)
			r9 = fma(r15, W[8][2], r12)
			r12 = fma(r15, W[10][2], r6)
			r6 = fma(r8, W[11][3], r11)
			r11 = fma(r8, W[9][3], r13)
			r13 = fma(r8, W[8][3], r9)
			r9 = fma(r8, W[10][3], r12)
			r8 = (r6 + W[11][4])
			r6 = (r11 + W[9][4])
			r11 = (r13 + W[8][4])
			r13 = (r9 + W[10][4])
			r3 = r11
			r4 = r6
			r1 = r13
			r2 = r8
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

