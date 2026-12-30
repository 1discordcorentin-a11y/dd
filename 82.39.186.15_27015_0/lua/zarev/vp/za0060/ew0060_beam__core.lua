-- oink.industries
-- lua source: lua/zarev/vp/za0060/ew0060_beam__core.lua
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
local tobit = H.tobit
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r6 = fma(D[8][2], D[8][2], r5)
			r5 = (r2 + r3)
			r7 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r7)
			r8 = (r3 + r4)
			r9 = (r2 + r4)
			r10 = fma(r5, 0.5, (-0.5))
			r5 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = A.ScaleAttr[1]
			r11 = A.ScaleAttr[2]
			r12 = A.ScaleAttr[3]
			r13 = (r4 > 0.5)
			r14 = (r6 > 0.0)
			r6 = r7
			r15 = i2f(((r13 and tobit(-1) or 0)))
			if r14 then
				r13 = rsq(r7)
				r6 = r13
			end
			r13 = mn(0.0, r2)
			r7 = (r13 + (-0.0))
			r13 = clamp(r7, 0.0, 1.0)
			r7 = D[10][2]
			if r14 then
				r16 = (r6 * D[10][1])
				r15 = r16
			end
			r16 = (D[10][1] * D[10][1])
			r17 = (r13 + r9)
			r9 = (r11 * 1)
			r11 = (r12 * 1)
			r12 = fma(D[10][2], D[10][2], r16)
			r16 = (D[9][1] * D[9][1])
			K[26] = r15
			if r14 then
				r15 = (r6 * D[9][1])
				r13 = r15
			else
				r13 = 1.4012984643248171e-45
			end
			K[7] = r13
			if r14 then
				r13 = (r6 * D[8][1])
				r7 = r13
			end
			K[14] = r7
			if (not r14) then
				K[26] = 0
			end
			r7 = K[26]
			if (not r14) then
				K[7] = 0
			end
			r13 = K[7]
			if (not r14) then
				K[14] = 0
			end
			r14 = fma(D[9][2], D[9][2], r16)
			r16 = (r3 * 2.0)
			r6 = floor(r16)
			r16 = fma(D[9][3], D[9][3], r14)
			r14 = (r4 * 2.0)
			K[31] = (r11 * D[3][4])
			r11 = floor(r14)
			r14 = fma(D[10][3], D[10][3], r12)
			r12 = sqrt(r16)
			r15 = r16
			r18 = r14
			r19 = sqrt(r14)
			K[9] = (r9 * D[3][3])
			r9 = (r6 < 0.0)
			r20 = (r9 and 1.0 or 0.0)
			r9 = (r6 > 0.0)
			r6 = (r9 and 1.0 or 0.0)
			r9 = (r2 * 2.0)
			r21 = floor(r9)
			r9 = (r11 < 0.0)
			r22 = (r9 and 1.0 or 0.0)
			r9 = (r5 * 0)
			r5 = (r11 > 0.0)
			r11 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r20)
			r20 = (r5 + r6)
			K[12] = (r12 > 0.0)
			r12 = (r1 + D[2][4])
			r5 = (r8 * 0)
			r8 = (r21 < 0.0)
			r6 = (r8 and 1.0 or 0.0)
			r8 = (r21 > 0.0)
			r21 = (r8 and 1.0 or 0.0)
			r8 = (r10 * 0)
			r10 = (0.0 - r22)
			r22 = (r10 + r11)
			r11 = (r12 * r12)
			r10 = (0.0 - r6)
			r6 = (r10 + r21)
			r21 = fma(r8, 2.0, 0)
			r8 = fma(r9, 2.0, 0.087266460061073303)
			r9 = fma(r5, 2.0, 0)
			r5 = (r11 * 0)
			r11 = (r5 * 0.5)
			r10 = (r11 * (-1))
			r11 = (r5 * 0.5)
			r23 = (r11 * 0)
			r11 = (r5 * 0.5)
			r5 = (r11 * 0)
			r11 = (r17 * 1)
			r17 = (r20 * 0)
			r20 = (r22 * 0)
			r22 = (r19 > 0.0)
			r19 = (r6 * 0)
			r6 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = (r3 + (-0.5))
			K[17] = (r11 * D[3][2])
			r11 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = A.ScaleAttr[4]
			r3 = (r21 * r17)
			r27 = (r8 * r20)
			r28 = fma(r3, (-2.0), r21)
			r3 = (r9 * r19)
			r21 = (r17 * r6)
			r17 = (r20 * r24)
			r20 = fma(r27, (-2.0), r8)
			r8 = (r19 * r25)
			r19 = fma(r21, (-2.0), r6)
			r6 = fma(r17, (-2.0), r24)
			r24 = fma(r3, (-2.0), r9)
			r3 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r21 = fma(r8, (-2.0), r25)
			r25 = fma(r26, 0, r6)
			r6 = fma(r11, 0, r19)
			r19 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r8 = fma(r2, 0, r21)
			r2 = fma(r24, r1, r8)
			r8 = fma(r12, r3, r5)
			r3 = fma(r12, r9, r10)
			r10 = fma(r12, r17, r23)
			r17 = fma(r20, r1, r25)
			r25 = fma(r28, r1, r6)
			r28 = fma(r8, r4, r19)
			r8 = fma(r3, r4, r11)
			r3 = fma(r10, r4, r26)
			r4 = (r28 * D[4][1])
			r10 = cos(r2)
			r26 = (r28 * D[6][1])
			r11 = (r28 * D[5][1])
			r28 = cos(r17)
			r19 = sin(r17)
			r17 = sin(r2)
			r2 = fma(r8, D[4][2], r4)
			r4 = cos(r25)
			r6 = fma(r8, D[6][2], r26)
			r26 = sin(r25)
			r25 = fma(r8, D[5][2], r11)
			if K[12] then
				r8 = rsq(r16)
				r15 = r8
			end
			r8 = r15
			if r22 then
				r16 = rsq(r14)
				r18 = r16
			end
			K[24] = (0.0 - r17)
			r16 = fma(r3, D[4][3], r2)
			K[23] = (r10 * r4)
			r2 = (r4 * r28)
			K[8] = (r10 * r26)
			r14 = (r26 * r28)
			r11 = (r4 * r19)
			r4 = (r26 * r19)
			K[25] = (r10 * r28)
			K[10] = (r10 * r19)
			r19 = (0.0 - r11)
			K[11] = fma(r17, r14, r19)
			r19 = (0.0 - r14)
			K[27] = fma(r17, r11, r19)
			K[29] = fma(r17, r2, r4)
			K[13] = fma(r17, r4, r2)
			r17 = fma(r3, D[6][3], r6)
			r6 = fma(r3, D[5][3], r25)
			r25 = r18
			if K[12] then
				K[28] = (r15 * D[10][2])
			end
			if K[12] then
				K[30] = (r15 * D[9][2])
			end
			if K[12] then
				r3 = (r15 * D[8][2])
				r8 = r3
			end
			K[22] = r8
			if (not K[12]) then
				K[22] = 0
			end
			if r22 then
				r8 = (r18 * D[8][3])
				r13 = r8
			end
			K[20] = r13
			if (not r22) then
				K[20] = 0
			end
			if r22 then
				r13 = (r18 * D[9][3])
				r7 = r13
			end
			K[18] = r7
			if (not r22) then
				K[18] = 0
			end
			K[16] = (r16 + D[4][4])
			if r22 then
				r16 = (r18 * D[10][3])
				r25 = r16
			end
			K[15] = r25
			if (not r22) then
				K[15] = 0
			end
			K[21] = (r6 + D[5][4])
			K[19] = (r17 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[31] * r7)
			r7 = (K[9] * r5)
			r5 = (K[17] * r8)
			r8 = (r7 * K[24])
			r9 = fma(r5, K[25], r8)
			r8 = (r7 * K[23])
			r10 = (r7 * K[8])
			r11 = (0.0 * r7)
			r7 = fma(r5, K[29], r8)
			r8 = fma(0.0, r5, r11)
			r11 = fma(r5, K[11], r10)
			r5 = fma(K[10], r6, r9)
			r10 = fma(0.0, r6, r8)
			r8 = fma(K[27], r6, r7)
			r12 = fma(K[13], r6, r11)
			r11 = r7
			r7 = r9
			if K[12] then
				r11 = K[28]
			end
			r9 = r11
			if K[12] then
				r7 = K[30]
			end
			r11 = r7
			if (not K[12]) then
				r9 = 0
			end
			r7 = (0.0 + r5)
			if (not K[12]) then
				r11 = 0
			end
			r5 = (0.0 + r8)
			r8 = (r7 * K[26])
			r6 = (r7 * K[14])
			r13 = (r7 * K[7])
			r7 = fma(r5, r9, r8)
			r9 = fma(r5, K[22], r6)
			r6 = (0.0 + r12)
			r12 = fma(r5, r11, r13)
			r11 = fma(r6, K[20], r9)
			r9 = (r10 + 1.0)
			r10 = fma(r6, K[18], r12)
			r12 = fma(K[16], r9, r11)
			r11 = fma(r6, K[15], r7)
			r7 = fma(K[21], r9, r10)
			r10 = fma(K[19], r9, r11)
			r9 = (r12 * W[11][1])
			r11 = (r12 * W[8][1])
			r6 = (r12 * W[10][1])
			r13 = (r12 * W[9][1])
			r12 = fma(r7, W[8][2], r11)
			r11 = fma(r7, W[10][2], r6)
			r6 = fma(r7, W[11][2], r9)
			r9 = fma(r7, W[9][2], r13)
			r13 = fma(r10, W[8][3], r12)
			r12 = fma(r10, W[10][3], r11)
			r11 = fma(r10, W[11][3], r6)
			r6 = fma(r10, W[9][3], r9)
			r9 = (r13 + W[8][4])
			r13 = (r12 + W[10][4])
			r12 = (r11 + W[11][4])
			r11 = (r6 + W[9][4])
			r4 = r9
			r3 = r11
			r1 = r13
			r2 = r12
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

