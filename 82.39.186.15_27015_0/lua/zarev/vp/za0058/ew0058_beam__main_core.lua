-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_beam__main_core.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r5 = (D[8][1] * D[8][1])
			r6 = A.ScaleAttr[4]
			r7 = (D[9][1] * D[9][1])
			r8 = fma(D[8][2], D[8][2], r5)
			r5 = fma(D[9][2], D[9][2], r7)
			r7 = (r2 + r3)
			r9 = (r3 + r4)
			r10 = (r2 + r4)
			r11 = fma(r7, 0.5, (-0.5))
			r7 = (D[10][1] * D[10][1])
			r12 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = fma(D[10][2], D[10][2], r7)
			r7 = A.ScaleAttr[1]
			r13 = A.ScaleAttr[2]
			r14 = A.ScaleAttr[3]
			r15 = (r11 * 0)
			r11 = (r12 * 0)
			r12 = (r9 * 0)
			r9 = fma(r15, 2.0, 0)
			r15 = (r14 * 1)
			r14 = fma(D[9][3], D[9][3], r5)
			r5 = (r3 * 2.0)
			r16 = fma(D[8][3], D[8][3], r8)
			r8 = floor(r5)
			r5 = mn(0.0, r2)
			K[19] = (r15 * D[3][4])
			r15 = (r5 + (-0.0))
			r5 = clamp(r15, 0.0, 1.0)
			r15 = r16
			r17 = r14
			r18 = (r4 * 2.0)
			r19 = floor(r18)
			r18 = (r5 + r7)
			r7 = (r8 < 0.0)
			r5 = (r7 and 1.0 or 0.0)
			r7 = (r8 > 0.0)
			r8 = (r7 and 1.0 or 0.0)
			r7 = (r13 * 1)
			r13 = fma(D[10][3], D[10][3], r10)
			r10 = fma(r11, 2.0, 0)
			r11 = (r2 * 2.0)
			r20 = (0.0 - r5)
			r5 = (r20 + r8)
			r8 = floor(r11)
			K[15] = (r7 * D[3][3])
			r7 = (r19 < 0.0)
			r11 = (r7 and 1.0 or 0.0)
			r7 = fma(r12, 2.0, 0)
			r12 = (r19 > 0.0)
			r19 = (r12 and 1.0 or 0.0)
			r12 = sqrt(r13)
			r20 = (0.0 - r11)
			r11 = (r20 + r19)
			r19 = sqrt(r16)
			r20 = sqrt(r14)
			r21 = (r8 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r8 > 0.0)
			r8 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r22)
			r22 = (r21 + r8)
			K[14] = (r19 > 0.0)
			r19 = (r5 * 0)
			r5 = (r20 > 0.0)
			r20 = (r18 * 1)
			K[27] = (r12 > 0.0)
			r12 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r8 = A.InitRotateAttr[3]
			r21 = (r11 * 0)
			r11 = (r22 * 0)
			r22 = (r1 + D[2][4])
			K[10] = (r20 * D[3][2])
			r20 = (r10 * r21)
			r23 = (r7 * r11)
			r24 = (r9 * r19)
			r25 = (r22 * r22)
			r26 = fma(r20, (-2.0), r10)
			r10 = fma(r23, (-2.0), r7)
			r23 = (r25 * 0)
			r25 = (r19 * r12)
			r19 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r20 = A.LocalVecAttr[3]
			r27 = fma(r24, (-2.0), r9)
			r24 = fma(r25, (-2.0), r12)
			r25 = (r21 * r18)
			r21 = (r11 * r8)
			r11 = fma(r25, (-2.0), r18)
			r18 = (r23 * 0.5)
			r25 = (r18 * (-1))
			r18 = (r23 * 0.5)
			r12 = (r18 * 0)
			r18 = fma(r21, (-2.0), r8)
			r8 = (r23 * 0.5)
			r23 = (r8 * 0)
			r8 = (r3 + (-0.5))
			r21 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r29 = (r2 + (-0.5))
			r30 = (r4 + (-0.5))
			r31 = fma(r8, 0, r11)
			r11 = fma(r29, 0, r24)
			r24 = fma(r30, 0, r18)
			r30 = fma(r22, r7, r25)
			r7 = fma(r22, r20, r12)
			r12 = fma(r27, r1, r11)
			r11 = fma(r26, r1, r31)
			r26 = fma(r10, r1, r24)
			r10 = fma(r30, r6, r9)
			r9 = fma(r22, r19, r23)
			r19 = fma(r9, r6, r21)
			r9 = fma(r7, r6, r28)
			r7 = (r19 * D[6][1])
			r6 = cos(r12)
			r28 = (r19 * D[4][1])
			r21 = sin(r12)
			r12 = cos(r26)
			r22 = (r19 * D[5][1])
			K[7] = sin(r26)
			r26 = sin(r11)
			r19 = fma(r10, D[6][2], r7)
			r7 = cos(r11)
			r11 = fma(r10, D[4][2], r28)
			r28 = fma(r10, D[5][2], r22)
			if K[14] then
				r22 = rsq(r16)
				r15 = r22
			end
			if r5 then
				r22 = rsq(r14)
				r17 = r22
			end
			r22 = fma(r9, D[4][3], r11)
			K[31] = (r12 * r21)
			K[8] = (r12 * r6)
			r11 = (r26 * r6)
			r14 = (r21 * r7)
			K[29] = (r12 * r26)
			r16 = (r6 * r7)
			K[9] = (r12 * r7)
			r12 = (r26 * r21)
			r26 = fma(r9, D[6][3], r19)
			r19 = (0.0 - r11)
			K[28] = fma(K[7], r14, r19)
			r19 = fma(r9, D[5][3], r28)
			r28 = (0.0 - r14)
			K[11] = fma(K[7], r11, r28)
			K[30] = (0.0 - K[7])
			K[12] = fma(K[7], r16, r12)
			K[13] = fma(K[7], r12, r16)
			r12 = fma(r3, 0, 0)
			r3 = (r2 * 0)
			r2 = (r4 * 0)
			r4 = fma(r2, (-2.0), 0)
			r2 = r4
			r4 = r12
			if K[14] then
				r12 = (r15 * D[8][1])
				r16 = r12
			else
				r16 = 0
			end
			K[25] = r16
			if K[14] then
				K[24] = (r15 * D[9][1])
			end
			if K[14] then
				r16 = (r15 * D[10][1])
				r15 = r16
			else
				r15 = 0
			end
			K[22] = r15
			if (not K[14]) then
				K[22] = 0
			end
			if (not K[14]) then
				K[25] = 0
			end
			r15 = fma(r3, (-2.0), 0)
			r3 = r15
			if K[27] then
				K[26] = rsq(r13)
			end
			if r5 then
				r13 = (r17 * D[8][2])
				r2 = r13
			end
			K[21] = r2
			if (not r5) then
				K[21] = 0
			end
			if r5 then
				r2 = (r17 * D[10][2])
				r3 = r2
			end
			K[23] = r3
			if (not r5) then
				K[23] = 0
			end
			if r5 then
				r3 = (r17 * D[9][2])
				r4 = r3
			end
			K[20] = r4
			if (not r5) then
				K[20] = 0
			end
			K[18] = (r22 + D[4][4])
			K[17] = (r19 + D[5][4])
			K[16] = (r26 + D[6][4])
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
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[19] * r7)
			r7 = (K[15] * r8)
			r8 = (K[10] * r6)
			r6 = nx
			r9 = ny
			r10 = nz
			r11 = (r7 * K[30])
			r12 = (0.0 - r9)
			r13 = (K[7] * r12)
			r12 = fma(r8, K[9], r11)
			r11 = (r7 * K[31])
			r14 = fma(K[9], r6, r13)
			r13 = (K[8] * r9)
			r9 = (r7 * K[8])
			r15 = (0.0 * r7)
			r7 = fma(r8, K[12], r9)
			r9 = fma(0.0, r8, r15)
			r15 = fma(r8, K[28], r11)
			r11 = fma(K[29], r5, r12)
			r12 = fma(K[12], r6, r13)
			r13 = fma(K[29], r10, r14)
			r14 = fma(K[11], r5, r7)
			r7 = r12
			if K[14] then
				r7 = K[24]
			end
			r12 = r7
			if (not K[14]) then
				r12 = 0
			end
			r7 = r12
			r10 = fma(0.0, r5, r9)
			r9 = (0.0 + r11)
			r11 = fma(K[13], r5, r15)
			r15 = (r9 * r12)
			r12 = r15
			if K[27] then
				r7 = K[26]
			end
			r5 = (r13 * K[22])
			r13 = (r9 * K[22])
			r6 = (0.0 + r14)
			r14 = r5
			r5 = r7
			r8 = (r9 * K[25])
			r9 = fma(r6, K[21], r8)
			r8 = fma(r6, K[23], r13)
			r13 = fma(r6, K[20], r15)
			if K[27] then
				r15 = (r7 * D[8][3])
				r14 = r15
			end
			r15 = r14
			if (not K[27]) then
				r15 = 0
			end
			if K[27] then
				r14 = (r7 * D[10][3])
				r12 = r14
			end
			r14 = r12
			if (not K[27]) then
				r14 = 0
			end
			if K[27] then
				r12 = (r7 * D[9][3])
				r5 = r12
			end
			r12 = r5
			if (not K[27]) then
				r12 = 0
			end
			r5 = (0.0 + r11)
			r11 = fma(r5, r15, r9)
			r15 = fma(r5, r14, r8)
			r14 = fma(r5, r12, r13)
			r13 = (r10 + 1.0)
			r10 = fma(K[18], r13, r11)
			r11 = fma(K[16], r13, r15)
			r15 = fma(K[17], r13, r14)
			r14 = (r10 * W[11][1])
			r13 = (r10 * W[10][1])
			r5 = (r10 * W[8][1])
			r12 = (r10 * W[9][1])
			r10 = fma(r15, W[11][2], r14)
			r14 = fma(r15, W[10][2], r13)
			r13 = fma(r15, W[8][2], r5)
			r5 = fma(r15, W[9][2], r12)
			r15 = fma(r11, W[11][3], r10)
			r10 = fma(r11, W[10][3], r14)
			r14 = fma(r11, W[8][3], r13)
			r13 = fma(r11, W[9][3], r5)
			r5 = (r13 + W[9][4])
			r13 = (r15 + W[11][4])
			r15 = (r10 + W[10][4])
			r10 = (r14 + W[8][4])
			r2 = r10
			r4 = r5
			r1 = r15
			r3 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

