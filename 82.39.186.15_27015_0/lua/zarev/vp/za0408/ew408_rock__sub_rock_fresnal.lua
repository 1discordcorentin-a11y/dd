-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew408_rock__sub_rock_fresnal.lua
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
			r5 = A.RandomAttr[1]
			r7 = fma(D[10][2], D[10][2], r4)
			r4 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r7)
			r7 = A.ScaleAttr[1]
			r10 = (r4 > 0.0)
			r4 = sqrt(r9)
			r11 = (r6 > 0.0)
			r6 = mn(0.0, r5)
			r12 = r4
			if r10 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = (r4 > 0.0)
			r4 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r4 = 0
			end
			r8 = (r6 + (-0.0))
			r6 = clamp(r8, 0.0, 1.0)
			K[8] = r4
			if (not r11) then
				r2 = 0
			end
			K[11] = r2
			if r13 then
				r8 = rsq(r9)
				r12 = r8
			end
			r8 = r12
			if r10 then
				r12 = (r4 * D[8][1])
				K[22] = r12
			else
				K[22] = 0
			end
			if r10 then
				r12 = (r4 * D[9][1])
				K[13] = r12
			else
				K[13] = 0
			end
			if r11 then
				r12 = (r2 * D[8][2])
				r9 = r12
			else
				r9 = 0
			end
			K[10] = r9
			if r11 then
				r9 = (r2 * D[9][2])
				r12 = r9
			else
				r12 = 0
			end
			r9 = (r6 + r7)
			K[20] = r12
			if r10 then
				r10 = (r4 * D[10][1])
				K[8] = r10
			end
			if r11 then
				r10 = (r2 * D[10][2])
				K[11] = r10
			end
			if (not r11) then
				K[20] = 0
			end
			if (not r11) then
				K[10] = 0
			end
			if (not r13) then
				r8 = 0
			end
			K[16] = r8
			if r13 then
				r11 = (r8 * D[8][3])
				K[27] = r11
			else
				K[27] = 0
			end
			if r13 then
				r11 = (r8 * D[9][3])
				K[21] = r11
			else
				K[21] = 0
			end
			if r13 then
				r13 = (r8 * D[10][3])
				K[16] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[3]
			r8 = (r5 * 2.0)
			r11 = A.RandomAttr[2]
			r10 = floor(r8)
			r8 = (r3 + 0)
			r2 = (r13 * 2.0)
			r4 = floor(r2)
			r2 = (r11 * 2.0)
			r12 = (r10 < 0.0)
			r6 = (r12 and 1.0 or 0.0)
			r12 = floor(r2)
			r2 = (r10 > 0.0)
			r10 = (r2 and 1.0 or 0.0)
			r2 = (r5 + r11)
			r7 = (r11 + r13)
			r14 = (r5 + r13)
			r15 = (0.0 - r6)
			r6 = (r15 + r10)
			r10 = (r4 < 0.0)
			r15 = (r10 and 1.0 or 0.0)
			r10 = fma(r2, 0.5, (-0.5))
			r2 = (r4 > 0.0)
			r4 = (r2 and 1.0 or 0.0)
			r2 = fma(r7, 0.5, (-0.5))
			r7 = fma(r14, 0.5, (-0.5))
			r14 = fma(r8, 0, 1)
			r16 = (r12 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma(r8, 0, 1)
			r18 = (r12 > 0.0)
			r12 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r15)
			r15 = (r18 + r4)
			r18 = (r3 >= 0)
			r4 = (r18 and 1.0 or 0.0)
			r18 = (r1 * (-0.029146317580716615))
			r19 = fma(r8, 0, 1)
			r8 = (0.0 - r17)
			r17 = (r8 + r12)
			r12 = (r10 * 0.01745329238474369)
			r10 = (r2 * 0.052359879016876221)
			r2 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = fma(r4, (-1), 1)
			r22 = A.ScaleAttr[3]
			r23 = exp2(r18)
			r18 = fma(r4, (-1), 1)
			r24 = fma(r4, (-1), 1)
			r25 = (0.0 - r4)
			r26 = fma(r3, r25, r4)
			r4 = (r7 * 0.087266460061073303)
			r7 = fma(r12, 2.0, 0.052359879016876221)
			r12 = fma(r10, 2.0, 0.087266460061073303)
			r10 = (r6 * 1)
			r6 = fma(r16, r26, r18)
			r18 = fma(r4, 2.0, 0.12217304855585098)
			r4 = fma(r19, r26, r21)
			r19 = A.ScaleAttr[2]
			r21 = fma(r14, r26, r24)
			r26 = A.ScaleAttr[4]
			r14 = fma(r23, (-50.000047683761295), 50.000047683761295)
			r23 = (r17 * 1)
			r17 = fma(r3, 1, r6)
			r6 = fma(r3, 1, r4)
			r4 = (r15 * 1)
			r15 = fma(r3, 1, r21)
			r3 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r16 = (r7 * r23)
			r25 = (r9 * r17)
			r9 = (r23 * r2)
			r23 = (r10 * r20)
			r17 = (r6 * r22)
			r22 = (r1 + D[2][4])
			r1 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r28 = fma(r16, (-2.0), r7)
			r7 = (r5 + (-0.5))
			r5 = fma(r9, (-2.0), r2)
			r9 = fma(r23, (-2.0), r20)
			r20 = (r12 * r4)
			r23 = (r22 * r22)
			r2 = (r18 * r10)
			r10 = (r4 * r8)
			r4 = (r13 + (-0.5))
			r13 = fma(r20, (-2.0), r12)
			r12 = (r23 * 0)
			r23 = fma(r7, 6.2831854820251465, r5)
			r7 = fma(r2, (-2.0), r18)
			r18 = fma(r10, (-2.0), r8)
			r8 = fma(r4, 6.2831854820251465, r9)
			r4 = (r11 + (-0.5))
			r11 = (r12 * 0.5)
			r9 = (r11 * (-1))
			r11 = (r12 * 0.5)
			r10 = (r11 * 0)
			r11 = (r12 * 0.5)
			r12 = (r11 * 0)
			r11 = fma(r4, 6.2831854820251465, r18)
			r18 = fma(r22, r3, r12)
			r12 = fma(r7, r14, r8)
			r7 = fma(r28, r14, r23)
			r23 = fma(r22, r21, r9)
			r21 = fma(r22, r24, r10)
			r10 = fma(r13, r14, r11)
			r11 = fma(r18, r26, r1)
			K[24] = (r17 * D[3][4])
			r17 = fma(r23, r26, r6)
			r6 = cos(r12)
			r23 = (r11 * D[5][1])
			r18 = sin(r7)
			r1 = cos(r7)
			r7 = (r15 * r19)
			r15 = cos(r10)
			r19 = fma(r21, r26, r27)
			r26 = sin(r10)
			r10 = (r11 * D[6][1])
			r27 = (r11 * D[4][1])
			r11 = fma(r17, D[5][2], r23)
			r23 = sin(r12)
			K[7] = (r25 * D[3][2])
			K[28] = (r7 * D[3][3])
			r7 = fma(r17, D[6][2], r10)
			r10 = fma(r17, D[4][2], r27)
			K[30] = (r6 * r18)
			K[12] = (r6 * r1)
			r17 = (r18 * r15)
			K[14] = (r6 * r15)
			r27 = (r15 * r1)
			r15 = (r18 * r26)
			r18 = (r1 * r26)
			K[18] = (r6 * r26)
			K[19] = fma(r23, r27, r15)
			K[15] = fma(r23, r15, r27)
			r27 = (0.0 - r18)
			K[17] = fma(r23, r17, r27)
			r27 = (0.0 - r17)
			K[23] = fma(r23, r18, r27)
			K[25] = (0.0 - r23)
			r23 = fma(r19, D[5][3], r11)
			r11 = fma(r19, D[6][3], r7)
			r7 = fma(r19, D[4][3], r10)
			K[29] = (r7 + D[4][4])
			K[26] = (r23 + D[5][4])
			K[9] = (r11 + D[6][4])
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
			r6 = (K[24] * r7)
			r7 = (K[28] * r5)
			r5 = (K[7] * r8)
			r8 = (r7 * K[25])
			r9 = (r7 * K[12])
			r10 = fma(r5, K[14], r8)
			r8 = (r7 * K[30])
			r11 = fma(r5, K[19], r9)
			r9 = (0.0 * r7)
			r7 = fma(K[18], r6, r10)
			r10 = fma(r5, K[17], r8)
			r8 = fma(K[23], r6, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r5, r9)
			r9 = fma(K[15], r6, r10)
			r10 = (0.0 + r8)
			r8 = (r11 * K[22])
			r5 = fma(0.0, r6, r7)
			r6 = (r11 * K[13])
			r7 = (r11 * K[8])
			r11 = fma(r10, K[10], r8)
			r8 = (0.0 + r9)
			r9 = fma(r10, K[20], r6)
			r6 = fma(r10, K[11], r7)
			r7 = fma(r8, K[27], r11)
			r11 = (r5 + 1.0)
			r5 = fma(r8, K[21], r9)
			r9 = fma(K[29], r11, r7)
			r7 = fma(r8, K[16], r6)
			r6 = fma(K[26], r11, r5)
			r5 = (r9 * W[0][1])
			r8 = fma(K[9], r11, r7)
			r11 = (r9 * W[1][1])
			r7 = fma(r6, W[0][2], r5)
			r5 = (r9 * W[2][1])
			r10 = fma(r6, W[1][2], r11)
			r11 = fma(r8, W[0][3], r7)
			r7 = fma(r6, W[2][2], r5)
			r5 = fma(r8, W[1][3], r10)
			r10 = (r11 + W[0][4])
			r11 = fma(r8, W[2][3], r7)
			r7 = (r5 + W[1][4])
			r5 = (r11 + W[2][4])
			r11 = (r5 + 0)
			r5 = (r10 * W[7][1])
			r12 = (r10 * W[6][1])
			r10 = fma(r7, W[6][2], r12)
			r12 = fma(r7, W[7][2], r5)
			r7 = fma(r11, W[6][3], r10)
			r10 = (r9 * W[3][1])
			r5 = fma(r11, W[7][3], r12)
			r11 = fma(r6, W[3][2], r10)
			r10 = fma(r8, W[3][3], r11)
			r11 = (r10 + W[3][4])
			r10 = (r9 * W[9][1])
			r12 = (r9 * W[11][1])
			r13 = (r9 * W[8][1])
			r9 = fma(r11, W[7][4], r5)
			r5 = (1.0 / r9)
			r9 = fma(r6, W[11][2], r12)
			r12 = fma(r6, W[8][2], r13)
			r13 = fma(r6, W[9][2], r10)
			r6 = fma(r11, W[6][4], r7)
			r7 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[8][3], r12)
			r12 = fma(r8, W[9][3], r13)
			r8 = (r6 * r5)
			r6 = (r7 + W[11][4])
			r2 = r6
			r7 = (r9 + W[8][4])
			r9 = (r12 + W[9][4])
			r4 = r7
			r7 = (r8 * r6)
			r3 = r9
			r1 = r7
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

