-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_beam__dust_base.lua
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
		r2 = r3
		if K[5] then
			r2 = W[18][2]
		end
		if K[5] then
			r3 = (r2 * 5.0)
			K[4] = f2i(r3)
		end
		if (not K[6]) then
		else
			r3 = A.RandomAttr[1]
			r2 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = mn(0.0, r3)
			r9 = (r8 + (-0.0))
			r8 = clamp(r9, 0.0, 1.0)
			r9 = (r8 + r5)
			r8 = (r6 * 1)
			r6 = (D[9][1] * D[9][1])
			r5 = (D[8][1] * D[8][1])
			r10 = (D[10][1] * D[10][1])
			r11 = fma(D[9][2], D[9][2], r6)
			r6 = (r3 + r2)
			r12 = (r2 + r4)
			r13 = (r3 + r4)
			r14 = fma(D[10][2], D[10][2], r10)
			r10 = fma(r6, 0.5, (-0.5))
			r6 = fma(r12, 0.5, (-0.5))
			r12 = fma(r13, 0.5, (-0.5))
			r13 = (r2 * 2.0)
			r15 = (r3 * 2.0)
			r16 = floor(r15)
			r15 = fma(D[9][3], D[9][3], r11)
			r11 = (r1 * (-1/0))
			r17 = fma(D[8][2], D[8][2], r5)
			r5 = floor(r13)
			r13 = (r7 * 1)
			r7 = (r4 * 2.0)
			r18 = floor(r7)
			r7 = r15
			K[14] = (r13 * D[3][4])
			r13 = exp2(r11)
			r11 = fma(D[10][3], D[10][3], r14)
			r14 = (r6 * 0)
			r6 = sqrt(r11)
			r19 = (r5 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r5 > 0.0)
			r5 = (r19 and 1.0 or 0.0)
			r19 = fma(D[8][3], D[8][3], r17)
			r17 = (r16 < 0.0)
			r21 = (r17 and 1.0 or 0.0)
			K[31] = (r8 * D[3][3])
			r8 = sqrt(r19)
			r17 = (r16 > 0.0)
			r16 = (r17 and 1.0 or 0.0)
			r17 = (r10 * 0)
			r10 = r11
			r22 = fma(r13, (-1), 1)
			r13 = (0.0 - r20)
			r20 = (r13 + r5)
			r5 = (r18 < 0.0)
			r13 = (r5 and 1.0 or 0.0)
			r5 = (r18 > 0.0)
			r18 = (r5 and 1.0 or 0.0)
			r5 = sqrt(r15)
			r23 = (r1 + D[2][4])
			r1 = (r12 * 0)
			r12 = fma(r17, 2.0, 0)
			r17 = (0.0 - r13)
			r13 = (r17 + r18)
			r18 = fma(r14, 2.0, 0)
			r14 = (r23 * r23)
			K[16] = (r8 > 0.0)
			r8 = fma(r1, 2.0, 0)
			r1 = (0.0 - r21)
			r21 = (r1 + r16)
			r16 = (r5 > 0.0)
			r5 = (r14 * 0)
			r14 = (r5 * 0.5)
			r1 = (r14 * (-1))
			r14 = (r5 * 0.5)
			r17 = (r14 * 0)
			r14 = (r5 * 0.5)
			r5 = (r14 * 0)
			r14 = (r6 > 0.0)
			r6 = (r20 * 0)
			r20 = (r9 * 1)
			r9 = (r21 * 0)
			r21 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = (r13 * 0)
			r13 = (r3 + (-0.5))
			r3 = (r4 + (-0.5))
			K[30] = (r20 * D[3][2])
			r20 = (r12 * r6)
			r4 = A.ScaleAttr[4]
			r27 = (r8 * r9)
			r28 = fma(r20, (-2.0), r12)
			r20 = (r18 * r26)
			r12 = (r6 * r21)
			r6 = (r26 * r24)
			r26 = fma(r20, (-2.0), r18)
			r18 = fma(r12, (-2.0), r21)
			r12 = fma(r27, (-2.0), r8)
			r8 = fma(r6, (-2.0), r24)
			r24 = (r9 * r25)
			r9 = A.LocalVecAttr[1]
			r6 = A.LocalVecAttr[2]
			r27 = A.LocalVecAttr[3]
			r21 = fma(r24, (-2.0), r25)
			r25 = (r2 + (-0.5))
			r24 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r30 = fma(r13, 0, r18)
			r18 = fma(r3, 0, r21)
			r21 = fma(r25, 0, r8)
			r8 = fma(r12, r22, r18)
			r18 = fma(r26, r22, r21)
			r26 = fma(r23, r9, r5)
			r5 = fma(r23, r6, r1)
			r6 = fma(r23, r27, r17)
			r17 = fma(r28, r22, r30)
			r30 = fma(r26, r4, r24)
			r26 = fma(r5, r4, r20)
			r20 = fma(r6, r4, r29)
			r4 = fma(r2, 0, 0.30000001192092896)
			r29 = fma(r2, 0, 0.5)
			r2 = r29
			r29 = r4
			r4 = (r30 * D[6][1])
			r6 = cos(r8)
			r5 = (r30 * D[5][1])
			r24 = cos(r17)
			r22 = (r30 * D[4][1])
			r30 = sin(r17)
			r17 = sin(r18)
			r28 = fma(r26, D[6][2], r4)
			r4 = cos(r18)
			r18 = fma(r26, D[5][2], r5)
			r5 = fma(r26, D[4][2], r22)
			r26 = sin(r8)
			if r14 then
				r8 = rsq(r11)
				r10 = r8
			end
			K[7] = (r6 * r24)
			r8 = (r24 * r17)
			r11 = (r24 * r4)
			r24 = (r30 * r4)
			r22 = (r30 * r17)
			K[10] = (r6 * r4)
			K[12] = (r6 * r30)
			K[11] = (r6 * r17)
			r17 = (0.0 - r8)
			K[13] = fma(r26, r24, r17)
			r17 = (0.0 - r24)
			K[15] = fma(r26, r8, r17)
			K[17] = fma(r26, r11, r22)
			K[20] = fma(r26, r22, r11)
			r22 = fma(r20, D[5][3], r18)
			K[22] = (0.0 - r26)
			r26 = fma(r20, D[6][3], r28)
			r28 = fma(r20, D[4][3], r5)
			if K[16] then
				r5 = rsq(r19)
				r19 = r5
			else
				r19 = 0
			end
			r5 = r19
			if r16 then
				r20 = rsq(r15)
				r15 = r20
			else
				r15 = 0
			end
			if K[16] then
				r20 = (r19 * D[8][1])
				r2 = r20
			end
			K[23] = r2
			if K[16] then
				K[21] = (r19 * D[9][1])
			end
			if K[16] then
				r2 = (r19 * D[10][1])
				r5 = r2
			end
			K[26] = r5
			if (not K[16]) then
				K[26] = 0
			end
			if (not K[16]) then
				K[23] = 0
			end
			r5 = K[23]
			if r16 then
				r2 = (r15 * D[10][2])
				r7 = r2
			end
			K[28] = r7
			if (not r16) then
				K[28] = 0
			end
			r7 = K[28]
			if r16 then
				r2 = (r15 * D[8][2])
				r29 = r2
			end
			K[18] = r29
			if (not r16) then
				K[18] = 0
			end
			r29 = K[18]
			if r16 then
				r2 = (r15 * D[9][2])
				r5 = r2
			end
			K[27] = r5
			if (not r16) then
				K[27] = 0
			end
			r16 = K[27]
			if r14 then
				r5 = (r10 * D[10][3])
				r29 = r5
			end
			K[25] = r29
			if r14 then
				r29 = (r10 * D[8][3])
				r16 = r29
			end
			K[9] = r16
			if r14 then
				r16 = (r10 * D[9][3])
				r7 = r16
			end
			K[8] = r7
			if (not r14) then
				K[25] = 0
			end
			if (not r14) then
				K[9] = 0
			end
			if (not r14) then
				K[8] = 0
			end
			K[29] = (r26 + D[6][4])
			K[24] = (r28 + D[4][4])
			K[19] = (r22 + D[5][4])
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[14] * r7)
			r7 = (K[31] * r5)
			r5 = (K[30] * r8)
			r8 = (r7 * K[22])
			r9 = (r7 * K[12])
			r10 = (r7 * K[7])
			r11 = fma(r5, K[13], r9)
			r9 = (0.0 * r7)
			r7 = fma(r5, K[17], r10)
			r10 = fma(r5, K[10], r8)
			r8 = fma(0.0, r5, r9)
			r5 = fma(K[15], r6, r7)
			r7 = fma(K[11], r6, r10)
			r10 = fma(K[20], r6, r11)
			r11 = fma(0.0, r6, r8)
			r6 = r8
			if K[16] then
				r6 = K[21]
			end
			r8 = r6
			if (not K[16]) then
				r8 = 0
			end
			r6 = (0.0 + r7)
			r7 = (r6 * K[26])
			r9 = (0.0 + r5)
			r5 = (r6 * K[23])
			r12 = (r6 * r8)
			r8 = fma(r9, K[28], r7)
			r7 = fma(r9, K[18], r5)
			r5 = fma(r9, K[27], r12)
			r12 = (0.0 + r10)
			r10 = fma(r12, K[25], r8)
			r8 = fma(r12, K[9], r7)
			r7 = fma(r12, K[8], r5)
			r12 = (r11 + 1.0)
			r11 = fma(K[29], r12, r10)
			r10 = fma(K[24], r12, r8)
			r8 = fma(K[19], r12, r7)
			r12 = (r10 * W[10][1])
			r7 = (r10 * W[8][1])
			r5 = fma(r8, W[10][2], r12)
			r12 = fma(r8, W[8][2], r7)
			r7 = (r10 * W[9][1])
			r9 = (r10 * W[11][1])
			r10 = fma(r11, W[8][3], r12)
			r12 = fma(r8, W[9][2], r7)
			r7 = fma(r8, W[11][2], r9)
			r9 = fma(r11, W[10][3], r5)
			r5 = fma(r11, W[9][3], r12)
			r12 = fma(r11, W[11][3], r7)
			r11 = (r5 + W[9][4])
			r5 = (r9 + W[10][4])
			r9 = (r10 + W[8][4])
			r10 = (r12 + W[11][4])
			r2 = r9
			r4 = r11
			r1 = r5
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

