-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew408_rock__sub_rock_base.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
			r5 = (D[8][1] * D[8][1])
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[8][3], D[8][3], r7)
			r7 = sqrt(r5)
			r9 = fma(D[9][3], D[9][3], r8)
			r8 = mn(0.0, r4)
			r10 = sqrt(r9)
			r11 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r11)
			r12 = (r8 + (-0.0))
			r8 = clamp(r12, 0.0, 1.0)
			r12 = (r7 > 0.0)
			r7 = (r8 + r2)
			r8 = (r10 > 0.0)
			r10 = (r6 > 0.0)
			r6 = D[10][3]
			if r12 then
				r2 = rsq(r5)
				r5 = r2
			else
				r5 = 0
			end
			r2 = r5
			if (not r12) then
				r2 = 0
			end
			K[25] = r2
			if r8 then
				r5 = rsq(r9)
				r9 = r5
			else
				r9 = 0
			end
			r5 = r9
			if r10 then
				r13 = rsq(r11)
				r6 = r13
			end
			r13 = r6
			if r12 then
				r6 = (r2 * D[8][1])
				K[14] = r6
			else
				K[14] = 0
			end
			if r12 then
				r6 = (r2 * D[9][1])
				K[19] = r6
			else
				K[19] = 0
			end
			if r8 then
				r6 = (r9 * D[8][2])
				r11 = r6
			else
				r11 = 0
			end
			K[15] = r11
			if r8 then
				r11 = (r9 * D[9][2])
				r6 = r11
			else
				r6 = 0
			end
			K[12] = r6
			if r12 then
				r12 = (r2 * D[10][1])
				K[25] = r12
			end
			if r8 then
				r12 = (r9 * D[10][2])
				r5 = r12
			end
			K[17] = r5
			if (not r8) then
				K[17] = 0
			end
			if (not r8) then
				K[12] = 0
			end
			if (not r8) then
				K[15] = 0
			end
			if (not r10) then
				r13 = 0
			end
			K[13] = r13
			if r10 then
				r8 = (r13 * D[8][3])
				K[16] = r8
			else
				K[16] = 0
			end
			if r10 then
				r8 = (r13 * D[9][3])
				K[7] = r8
			else
				K[7] = 0
			end
			if r10 then
				r10 = (r13 * D[10][3])
				K[13] = r10
			end
			r10 = (1.0 / r3)
			r3 = (r1 * r10)
			r10 = A.RandomAttr[3]
			r13 = A.RandomAttr[2]
			r8 = (r4 + r10)
			r5 = (r4 + r13)
			r12 = (r13 + r10)
			r9 = fma(r5, 0.5, (-0.5))
			r5 = fma(r12, 0.5, (-0.5))
			r12 = fma(r8, 0.5, (-0.5))
			r8 = (r4 * 2.0)
			r2 = (r13 * 2.0)
			r6 = floor(r8)
			r8 = floor(r2)
			r2 = (r10 * 2.0)
			r11 = (r3 + 0)
			r14 = floor(r2)
			r2 = (r5 * 0.052359879016876221)
			r5 = (r12 * 0.087266460061073303)
			r12 = (r6 < 0.0)
			r15 = (r12 and 1.0 or 0.0)
			r12 = (r6 > 0.0)
			r6 = (r12 and 1.0 or 0.0)
			r12 = (r8 < 0.0)
			r16 = (r12 and 1.0 or 0.0)
			r12 = fma(r11, 0, 1)
			r17 = (r8 > 0.0)
			r8 = (r17 and 1.0 or 0.0)
			r17 = fma(r11, 0, 1)
			r18 = fma(r11, 0, 1)
			r11 = (r14 > 0.0)
			r19 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r16)
			r16 = (r11 + r8)
			r11 = (r14 < 0.0)
			r14 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r14)
			r14 = (r11 + r19)
			r11 = (r9 * 0.01745329238474369)
			r9 = fma(r5, 2.0, 0.12217304855585098)
			r5 = (r3 >= 0)
			r19 = (r5 and 1.0 or 0.0)
			r5 = (r1 * (-0.029146317580716615))
			r8 = (0.0 - r15)
			r15 = (r8 + r6)
			r6 = A.ScaleAttr[2]
			r8 = fma(r19, (-1), 1)
			r20 = (r3 >= 1)
			r3 = (r20 and 1.0 or 0.0)
			r20 = exp2(r5)
			r5 = (r16 * 1)
			r16 = A.ScaleAttr[3]
			r21 = fma(r19, (-1), 1)
			r22 = (0.0 - r3)
			r23 = fma(r19, r22, r19)
			r22 = fma(r19, (-1), 1)
			r19 = (r14 * 1)
			r14 = fma(r11, 2.0, 0.052359879016876221)
			r11 = fma(r2, 2.0, 0.087266460061073303)
			r2 = fma(r20, (-50.000047683761295), 50.000047683761295)
			r20 = fma(r17, r23, r21)
			r21 = A.ScaleAttr[4]
			r17 = fma(r12, r23, r8)
			r8 = fma(r18, r23, r22)
			r22 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r12 = fma(r3, 1, r20)
			r20 = (r15 * 1)
			r15 = (r14 * r5)
			r24 = fma(r3, 1, r17)
			r17 = fma(r3, 1, r8)
			r3 = (r24 * r6)
			r24 = (r7 * r12)
			r7 = (r11 * r19)
			r12 = (r9 * r20)
			r6 = (r17 * r16)
			r16 = fma(r15, (-2.0), r14)
			r15 = (r1 + D[2][4])
			r1 = fma(r7, (-2.0), r11)
			r7 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r17 = (r5 * r22)
			r5 = fma(r12, (-2.0), r9)
			r12 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r25 = (r15 * r15)
			r26 = fma(r17, (-2.0), r22)
			r22 = (r20 * r18)
			r20 = (r19 * r23)
			r19 = (r25 * 0)
			r25 = fma(r20, (-2.0), r23)
			r23 = fma(r22, (-2.0), r18)
			r18 = (r19 * 0.5)
			r22 = (r18 * 0)
			r18 = (r19 * 0.5)
			r20 = (r18 * (-1))
			r18 = (r19 * 0.5)
			r19 = (r18 * 0)
			r18 = (r4 + (-0.5))
			r4 = (r10 + (-0.5))
			r10 = (r13 + (-0.5))
			r13 = fma(r18, 6.2831854820251465, r26)
			r26 = fma(r4, 6.2831854820251465, r23)
			r23 = fma(r10, 6.2831854820251465, r25)
			r25 = fma(r15, r7, r22)
			r22 = fma(r15, r11, r20)
			r11 = fma(r15, r14, r19)
			r19 = fma(r16, r2, r13)
			K[22] = (r6 * D[3][4])
			r6 = fma(r5, r2, r26)
			r5 = fma(r1, r2, r23)
			r1 = fma(r25, r21, r12)
			r12 = fma(r22, r21, r9)
			r9 = fma(r11, r21, r8)
			K[30] = (r24 * D[3][2])
			K[10] = (r3 * D[3][3])
			r3 = (r1 * D[6][1])
			r24 = (r1 * D[4][1])
			r8 = (r1 * D[5][1])
			r1 = cos(r19)
			r11 = fma(r12, D[6][2], r3)
			r3 = sin(r19)
			r19 = cos(r6)
			r21 = fma(r12, D[4][2], r24)
			r24 = fma(r12, D[5][2], r8)
			r8 = cos(r5)
			r12 = sin(r5)
			r5 = sin(r6)
			r6 = fma(r9, D[6][3], r11)
			r11 = fma(r9, D[4][3], r21)
			r21 = fma(r9, D[5][3], r24)
			r24 = (r1 * r8)
			r9 = (r3 * r8)
			K[26] = (r19 * r8)
			K[23] = (r19 * r3)
			r8 = (r12 * r3)
			r3 = (r12 * r1)
			K[20] = (r1 * r19)
			K[28] = (0.0 - r5)
			K[29] = (r12 * r19)
			K[18] = fma(r5, r24, r8)
			K[21] = fma(r5, r8, r24)
			r24 = (0.0 - r3)
			K[24] = fma(r5, r9, r24)
			r24 = (0.0 - r9)
			K[27] = fma(r5, r3, r24)
			K[11] = (r11 + D[4][4])
			K[9] = (r21 + D[5][4])
			K[8] = (r6 + D[6][4])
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[22] * r7)
			r7 = (K[30] * r8)
			r8 = (K[10] * r5)
			r5 = (r8 * K[28])
			r9 = (r8 * K[20])
			r10 = fma(r7, K[26], r5)
			r5 = (r8 * K[23])
			r11 = (0.0 * r8)
			r8 = fma(r7, K[18], r9)
			r9 = fma(K[29], r6, r10)
			r10 = fma(r7, K[24], r5)
			r5 = fma(0.0, r7, r11)
			r11 = fma(K[27], r6, r8)
			r8 = (0.0 + r9)
			r9 = fma(0.0, r6, r5)
			r5 = fma(K[21], r6, r10)
			r6 = (0.0 + r11)
			r11 = (r8 * K[19])
			r10 = (r8 * K[25])
			r7 = (r8 * K[14])
			r8 = fma(r6, K[12], r11)
			r11 = (0.0 + r5)
			r5 = fma(r6, K[17], r10)
			r10 = fma(r6, K[15], r7)
			r7 = fma(r11, K[7], r8)
			r8 = (r9 + 1.0)
			r9 = fma(r11, K[16], r10)
			r10 = fma(r11, K[13], r5)
			r5 = fma(K[11], r8, r9)
			r9 = fma(K[9], r8, r7)
			r7 = (r5 * W[0][1])
			r11 = fma(K[8], r8, r10)
			r8 = (r5 * W[1][1])
			r10 = fma(r9, W[0][2], r7)
			r7 = (r5 * W[2][1])
			r6 = fma(r9, W[1][2], r8)
			r8 = fma(r11, W[0][3], r10)
			r10 = fma(r9, W[2][2], r7)
			r7 = fma(r11, W[1][3], r6)
			r6 = (r8 + W[0][4])
			r8 = fma(r11, W[2][3], r10)
			r10 = (r7 + W[1][4])
			r7 = (r8 + W[2][4])
			r8 = (r5 * W[11][1])
			r12 = (r5 * W[3][1])
			r13 = (r5 * W[9][1])
			r14 = (r5 * W[8][1])
			r5 = fma(r9, W[8][2], r14)
			r14 = fma(r9, W[3][2], r12)
			r12 = fma(r9, W[11][2], r8)
			r8 = fma(r9, W[9][2], r13)
			r9 = fma(r11, W[8][3], r5)
			r5 = fma(r11, W[3][3], r14)
			r14 = fma(r11, W[11][3], r12)
			r12 = fma(r11, W[9][3], r8)
			r8 = (r7 + 0)
			r7 = (r6 * W[7][1])
			r11 = (r6 * W[6][1])
			r6 = (r5 + W[3][4])
			r5 = fma(r10, W[7][2], r7)
			r7 = fma(r8, W[7][3], r5)
			r5 = fma(r10, W[6][2], r11)
			r11 = fma(r6, W[7][4], r7)
			r7 = fma(r8, W[6][3], r5)
			r5 = (1.0 / r11)
			r11 = fma(r6, W[6][4], r7)
			r7 = (r11 * r5)
			r5 = (r14 + W[11][4])
			r14 = (r12 + W[9][4])
			r12 = (r9 + W[8][4])
			r9 = (r7 * r5)
			r4 = r12
			r3 = r14
			r1 = r9
			r2 = r5
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

