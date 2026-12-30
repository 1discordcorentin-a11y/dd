-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_whirlpool__yuka_shiro.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r3 = A.RandomAttr[3]
			r2 = A.RandomAttr[1]
			r4 = (D[9][1] * D[9][1])
			r5 = A.RandomAttr[2]
			r6 = (D[8][1] * D[8][1])
			r7 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[8][2], D[8][2], r6)
			r6 = (D[10][1] * D[10][1])
			r8 = fma(D[10][2], D[10][2], r6)
			r6 = (r2 + r3)
			r9 = (r2 + r5)
			r10 = (r5 + r3)
			r11 = A.ScaleAttr[1]
			r12 = A.ScaleAttr[2]
			r13 = A.ScaleAttr[3]
			r14 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = fma(r6, 0.5, (-0.5))
			r6 = (r9 * 0)
			r9 = fma(D[9][3], D[9][3], r7)
			r7 = (r12 * 1)
			r12 = (r5 * 2.0)
			r15 = floor(r12)
			r12 = mn(0.0, r2)
			r16 = fma(D[8][3], D[8][3], r4)
			r4 = (r13 * 1)
			r13 = (r3 * 2.0)
			r17 = floor(r13)
			K[13] = (r7 * D[3][3])
			r7 = (r12 + (-0.0))
			r12 = clamp(r7, 0.0, 1.0)
			K[12] = (r4 * D[3][4])
			r4 = (r12 + r11)
			r12 = r16
			r11 = r9
			r7 = (r14 * 0)
			r14 = (r10 * 0)
			r10 = fma(r6, 2.0, 0)
			r6 = fma(D[10][3], D[10][3], r8)
			r8 = (r17 < 0.0)
			r13 = (r8 and 1.0 or 0.0)
			r8 = sqrt(r9)
			r18 = (r17 > 0.0)
			r17 = (r18 and 1.0 or 0.0)
			r18 = fma(r7, 2.0, 0)
			r7 = (r15 < 0.0)
			r19 = (r7 and 1.0 or 0.0)
			r7 = fma(r14, 2.0, 0)
			r14 = (r15 > 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = r6
			r20 = (0.0 - r13)
			r13 = (r20 + r17)
			r20 = (0.0 - r19)
			r19 = (r20 + r15)
			r20 = sqrt(r16)
			r15 = sqrt(r6)
			r17 = (r2 * 2.0)
			r21 = floor(r17)
			r17 = (r20 > 0.0)
			r20 = (r8 > 0.0)
			r8 = (r19 * 0)
			r19 = (r21 < 0.0)
			r22 = (r19 and 1.0 or 0.0)
			r19 = (r21 > 0.0)
			r21 = (r19 and 1.0 or 0.0)
			r19 = (r4 * 1)
			r4 = (r15 > 0.0)
			r15 = (0.0 - r22)
			r22 = (r15 + r21)
			r15 = (r22 * 0)
			K[23] = (r19 * D[3][2])
			r19 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r23 = (r13 * 0)
			r13 = (r18 * r8)
			r24 = (r10 * r23)
			r25 = fma(r13, (-2.0), r18)
			r18 = (r7 * r15)
			r13 = A.ScaleAttr[4]
			r26 = (r1 + D[2][4])
			r27 = fma(r24, (-2.0), r10)
			r10 = fma(r18, (-2.0), r7)
			r7 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r28 = (r8 * r19)
			r8 = (r26 * r26)
			r29 = (r15 * r21)
			r15 = fma(r28, (-2.0), r19)
			r19 = (r23 * r22)
			r23 = (r8 * 0)
			r8 = (r23 * 0.5)
			r28 = (r8 * (-1))
			r8 = fma(r19, (-2.0), r22)
			r19 = fma(r29, (-2.0), r21)
			r29 = (r23 * 0.5)
			r21 = (r29 * 0)
			r29 = (r23 * 0.5)
			r23 = (r29 * 0)
			r29 = (r2 + (-0.5))
			r22 = A.LocalPosAttr[1]
			r30 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r32 = (r3 + (-0.5))
			r3 = fma(r26, r7, r23)
			r7 = fma(r26, r18, r28)
			r18 = fma(r29, 0, r15)
			r29 = fma(r32, 0, r19)
			r19 = (r5 + (-0.5))
			r32 = fma(r25, r1, r18)
			r18 = fma(r10, r1, r29)
			r29 = fma(r19, 0, r8)
			r8 = fma(r26, r24, r21)
			r21 = fma(r27, r1, r29)
			r27 = fma(r3, r13, r22)
			r3 = fma(r7, r13, r30)
			r7 = fma(r8, r13, r31)
			r13 = (r27 * D[6][1])
			r8 = cos(r18)
			r31 = (r27 * D[5][1])
			r30 = sin(r18)
			r18 = cos(r32)
			r22 = (r27 * D[4][1])
			r27 = sin(r32)
			r32 = sin(r21)
			r1 = cos(r21)
			r21 = fma(r3, D[6][2], r13)
			r13 = fma(r3, D[5][2], r31)
			r31 = fma(r3, D[4][2], r22)
			if r17 then
				r3 = rsq(r16)
				r12 = r3
			end
			if r4 then
				r3 = rsq(r6)
				r14 = r3
			end
			K[30] = (r8 * r18)
			K[7] = (r8 * r27)
			r3 = (r18 * r32)
			r6 = (r27 * r1)
			r16 = (r18 * r1)
			r18 = (r27 * r32)
			K[24] = (r8 * r1)
			K[8] = (r8 * r32)
			r32 = (0.0 - r3)
			K[9] = fma(r30, r6, r32)
			r32 = (0.0 - r6)
			K[20] = fma(r30, r3, r32)
			K[10] = fma(r30, r16, r18)
			K[11] = fma(r30, r18, r16)
			K[28] = (0.0 - r30)
			r30 = fma(r7, D[6][3], r21)
			r21 = fma(r7, D[5][3], r13)
			r13 = fma(r7, D[4][3], r31)
			if r20 then
				r31 = rsq(r9)
				r9 = r31
			else
				r9 = 0
			end
			r31 = fma(r5, 0, 1)
			r5 = fma(r2, 0, 4)
			r2 = r31
			r31 = r5
			if r17 then
				r5 = (r12 * D[9][1])
				r7 = r5
			else
				r7 = 4
			end
			K[29] = r7
			if r17 then
				r7 = (r12 * D[8][1])
				r5 = r7
			else
				r5 = 0
			end
			K[27] = r5
			if r17 then
				r5 = (r12 * D[10][1])
				r12 = r5
			else
				r12 = 0
			end
			K[26] = r12
			if (not r17) then
				K[26] = 0
			end
			if (not r17) then
				K[29] = 0
			end
			if (not r17) then
				K[27] = 0
			end
			if r20 then
				r17 = (r9 * D[9][2])
				r11 = r17
			end
			K[18] = r11
			if (not r20) then
				K[18] = 0
			end
			if r20 then
				r11 = (r9 * D[10][2])
				r2 = r11
			end
			K[15] = r2
			if r20 then
				r2 = (r9 * D[8][2])
				r31 = r2
			end
			K[14] = r31
			if (not r20) then
				K[15] = 0
			end
			if (not r20) then
				K[14] = 0
			end
			r20 = K[14]
			if r4 then
				r31 = (r14 * D[10][3])
				r20 = r31
			end
			K[25] = r20
			if r4 then
				r20 = (r14 * D[9][3])
				r31 = r20
			else
				r31 = 1.4012984643248171e-45
			end
			K[22] = r31
			if (not r4) then
				K[25] = 0
			end
			if (not r4) then
				K[22] = 0
			end
			if r4 then
				r31 = (r14 * D[8][3])
				r14 = r31
			else
				r14 = 0
			end
			K[21] = r14
			if (not r4) then
				K[21] = 0
			end
			K[16] = (r30 + D[6][4])
			K[19] = (r21 + D[5][4])
			K[17] = (r13 + D[4][4])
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
			r8 = fma(0.5, (-1), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[13] * r8)
			r8 = (K[12] * r7)
			r7 = (K[23] * r6)
			r6 = (r5 * K[28])
			r9 = fma(r7, K[24], r6)
			r6 = (r5 * K[7])
			r10 = (0.0 * r5)
			r11 = (r5 * K[30])
			r5 = fma(0.0, r7, r10)
			r10 = fma(r7, K[9], r6)
			r6 = fma(r7, K[10], r11)
			r7 = fma(K[20], r8, r6)
			r6 = fma(K[8], r8, r9)
			r9 = fma(K[11], r8, r10)
			r10 = fma(0.0, r8, r5)
			r5 = (0.0 + r6)
			r6 = (r5 * K[27])
			r8 = (r5 * K[29])
			r11 = (0.0 + r7)
			r7 = (r5 * K[26])
			r5 = (0.0 + r9)
			r9 = fma(r11, K[18], r8)
			r8 = fma(r11, K[14], r6)
			r6 = fma(r11, K[15], r7)
			r11 = fma(r5, K[25], r6)
			r6 = fma(r5, K[22], r9)
			r9 = (r10 + 1.0)
			r10 = fma(r5, K[21], r8)
			r5 = fma(K[16], r9, r11)
			r11 = fma(K[19], r9, r6)
			r6 = fma(K[17], r9, r10)
			r10 = (r6 * W[11][1])
			r9 = (r6 * W[10][1])
			r8 = (r6 * W[9][1])
			r7 = fma(r11, W[11][2], r10)
			r10 = (r6 * W[8][1])
			r6 = fma(r11, W[10][2], r9)
			r9 = fma(r11, W[9][2], r8)
			r8 = fma(r5, W[11][3], r7)
			r7 = fma(r11, W[8][2], r10)
			r11 = fma(r5, W[10][3], r6)
			r6 = fma(r5, W[9][3], r9)
			r9 = fma(r5, W[8][3], r7)
			r5 = (r11 + W[10][4])
			r11 = (r8 + W[11][4])
			r8 = (r6 + W[9][4])
			r6 = (r9 + W[8][4])
			r3 = r6
			r4 = r8
			r1 = r5
			r2 = r11
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

