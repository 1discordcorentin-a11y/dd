-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_end__aura_ground.lua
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
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = A.ScaleAttr[1]
			r10 = sqrt(r8)
			r11 = (r6 > 0.0)
			r6 = (r2 > 0.0)
			r2 = (r10 > 0.0)
			r10 = mn(0.0, r4)
			if r11 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r11) then
				r12 = 0
			end
			K[27] = r12
			if r6 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r10 + (-0.0))
			r10 = clamp(r8, 0.0, 1.0)
			if (not r6) then
				r7 = 0
			end
			K[25] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r10 + r9)
			if r11 then
				r10 = (r12 * D[8][1])
				K[29] = r10
			else
				K[29] = 0
			end
			if r11 then
				r10 = (r12 * D[9][1])
				K[8] = r10
			else
				K[8] = 0
			end
			if r6 then
				r10 = (r7 * D[8][2])
				K[23] = r10
			else
				K[23] = 0
			end
			if r6 then
				r10 = (r7 * D[9][2])
				K[7] = r10
			else
				K[7] = 0
			end
			if r2 then
				r10 = (r5 * D[8][3])
				r9 = r10
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[11] = r9
			else
				K[11] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[27] = r11
			end
			if r6 then
				r6 = (r7 * D[10][2])
				K[25] = r6
			end
			if r2 then
				r6 = (r5 * D[10][3])
				K[9] = r6
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r7 = floor(r5)
			r5 = (r4 + r2)
			r11 = (r2 + r6)
			r12 = (r4 + r6)
			r9 = fma(r5, 0.5, (-0.5))
			r5 = fma(r11, 0.5, (-0.5))
			r11 = fma(r12, 0.5, (-0.5))
			r12 = (r6 * 2.0)
			r10 = floor(r12)
			r12 = (r7 < 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = (r7 > 0.0)
			r7 = (r12 and 1.0 or 0.0)
			r12 = (r2 * 2.0)
			r14 = floor(r12)
			r12 = (0.0 - r13)
			r13 = (r12 + r7)
			r12 = (r3 + (-0.49000000953674316))
			r7 = (r3 + 0)
			r15 = (r3 >= 0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r12, 0.29411760580993362, 1.4800000190734863)
			r17 = fma(r12, 0.29411760580993362, 1.4800000190734863)
			r18 = fma(r12, 0.29411760580993362, 1.4800000190734863)
			r12 = fma(r7, 0.73333339956071386, 1.2799999713897705)
			r19 = fma(r7, 0.73333339956071386, 1.2799999713897705)
			r20 = fma(r7, 0.73333339956071386, 1.2799999713897705)
			r7 = (r3 + (-0.15000000596046448))
			r21 = (r14 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r11 * 0)
			r11 = (r14 > 0.0)
			r14 = (r11 and 1.0 or 0.0)
			r11 = fma(r16, (-1.2799999713897705), 1.2799999713897705)
			r23 = (r10 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(r16, (-1.2799999713897705), 1.2799999713897705)
			r25 = (r10 > 0.0)
			r10 = (r25 and 1.0 or 0.0)
			r25 = (r1 * (-0.029146317580716615))
			r26 = (0.0 - r22)
			r22 = (r26 + r14)
			r26 = (r5 * 0.01745329238474369)
			r5 = (r3 >= 0.15000000596046448)
			r14 = (r5 and 1.0 or 0.0)
			r5 = fma(0.26470597774099625, r7, 1.3899999856948853)
			r27 = (0.0 - r24)
			r24 = (r27 + r10)
			r10 = fma(r16, (-1.2799999713897705), 1.2799999713897705)
			r27 = (r9 * 0)
			r9 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = (0.0 - r14)
			r31 = fma(r16, r30, r16)
			r16 = fma(0.26470597774099625, r7, 1.3899999856948853)
			r30 = fma(0.26470597774099625, r7, 1.3899999856948853)
			r7 = (r3 >= 0.49000000953674316)
			r32 = (r7 and 1.0 or 0.0)
			r7 = (r22 * 0)
			r22 = fma(r27, 2.0, 0)
			r27 = exp2(r25)
			r25 = fma(r21, 2.0, 0)
			r21 = fma(r12, r31, r11)
			r12 = (0.0 - r32)
			r11 = fma(r14, r12, r14)
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			r14 = fma(r19, r31, r23)
			r19 = fma(r20, r31, r10)
			r31 = fma(r26, 2.0, 0.034906584769487381)
			r26 = (r13 * 0)
			r13 = A.ScaleAttr[2]
			r10 = fma(r5, r11, r21)
			r5 = (0.0 - r3)
			r21 = fma(r32, r5, r32)
			r5 = fma(r16, r11, r14)
			r16 = A.ScaleAttr[4]
			r14 = (r24 * 0)
			r24 = A.ScaleAttr[3]
			r32 = fma(r30, r11, r19)
			r30 = fma(r27, (-50.000047683761295), 50.000047683761295)
			r27 = fma(r15, r21, r10)
			r10 = fma(r17, r21, r5)
			r5 = (r22 * r7)
			r17 = (r31 * r14)
			r15 = (r26 * r29)
			r11 = fma(r18, r21, r32)
			r21 = (r1 + D[2][4])
			r1 = fma(r5, (-2.0), r22)
			r5 = fma(r17, (-2.0), r31)
			r17 = A.LocalVecAttr[1]
			r31 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r18 = (r14 * r28)
			r14 = fma(r15, (-2.0), r29)
			r15 = A.LocalPosAttr[1]
			r29 = A.LocalPosAttr[2]
			r32 = A.LocalPosAttr[3]
			r19 = (r25 * r26)
			r26 = (r6 + (-0.5))
			r6 = (r7 * r9)
			r7 = fma(r18, (-2.0), r28)
			r18 = (r2 + (-0.5))
			r2 = (r21 * r21)
			r28 = fma(r19, (-2.0), r25)
			r25 = fma(r26, 0, r14)
			r14 = fma(r6, (-2.0), r9)
			r6 = (r4 + (-0.5))
			r4 = fma(r18, 6.2831854820251465, r7)
			r7 = (r2 * 0)
			r2 = fma(r3, 1.6299999952316284, r27)
			r27 = fma(r3, 1.6299999952316284, r10)
			r10 = fma(r3, 1.6299999952316284, r11)
			r3 = fma(r6, 0, r14)
			r6 = fma(r28, r30, r25)
			r25 = fma(r5, r30, r4)
			r4 = (r7 * 0.5)
			r5 = (r4 * (-1))
			r4 = (r7 * 0.5)
			r28 = (r4 * 0)
			r4 = (r7 * 0.5)
			r7 = (r4 * 0)
			r4 = fma(r1, r30, r3)
			r3 = cos(r6)
			r30 = sin(r6)
			r6 = fma(r21, r17, r7)
			r7 = sin(r25)
			r17 = (r27 * r13)
			r13 = cos(r25)
			r25 = fma(r21, r22, r28)
			r22 = (r8 * r2)
			r2 = fma(r21, r31, r5)
			K[26] = sin(r4)
			K[30] = (r17 * D[3][3])
			r17 = cos(r4)
			r4 = (r10 * r24)
			r10 = fma(r6, r16, r15)
			r6 = fma(r25, r16, r32)
			r32 = fma(r2, r16, r29)
			r16 = (r3 * r7)
			r2 = (r13 * r30)
			K[10] = (r22 * D[3][2])
			r22 = (r3 * r13)
			r29 = (r7 * r30)
			K[15] = (r4 * D[3][4])
			r4 = (0.0 - r2)
			K[12] = fma(K[26], r16, r4)
			K[13] = (r17 * r7)
			K[14] = (r17 * r3)
			K[21] = fma(K[26], r29, r22)
			K[24] = fma(K[26], r22, r29)
			K[17] = (r17 * r30)
			K[19] = (r17 * r13)
			r17 = (0.0 - r16)
			K[28] = fma(K[26], r2, r17)
			r17 = (r10 * D[4][1])
			r2 = (r10 * D[6][1])
			r16 = fma(r32, D[4][2], r17)
			r17 = (r10 * D[5][1])
			r10 = fma(r32, D[6][2], r2)
			r2 = fma(r32, D[5][2], r17)
			r32 = fma(r6, D[4][3], r16)
			r16 = fma(r6, D[5][3], r2)
			K[22] = (r32 + D[4][4])
			r32 = fma(r6, D[6][3], r10)
			K[18] = (r16 + D[5][4])
			K[16] = (r32 + D[6][4])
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
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[30] * r5)
			r5 = (K[10] * r8)
			r8 = (K[15] * r7)
			r7 = (r6 * K[12])
			r9 = (r6 * K[14])
			r10 = fma(r5, K[21], r7)
			r7 = (0.0 * r6)
			r11 = (r6 * K[24])
			r6 = fma(r5, K[17], r9)
			r9 = fma(K[13], r8, r10)
			r10 = fma(r5, K[28], r11)
			r11 = (0.0 - r8)
			r12 = fma(K[26], r11, r6)
			r6 = fma(0.0, r5, r7)
			r5 = (0.0 + r9)
			r9 = fma(K[19], r8, r10)
			r10 = (0.0 + r12)
			r12 = fma(0.0, r8, r6)
			r8 = (r5 * K[29])
			r6 = (0.0 + r9)
			r9 = (r5 * K[8])
			r7 = (r5 * K[27])
			r5 = fma(r10, K[23], r8)
			r8 = (r12 + 1.0)
			r12 = fma(r10, K[7], r9)
			r9 = fma(r10, K[25], r7)
			r10 = fma(r6, K[20], r5)
			r5 = fma(r6, K[11], r12)
			r12 = fma(r6, K[9], r9)
			r9 = fma(K[22], r8, r10)
			r10 = fma(K[18], r8, r5)
			r5 = (r9 * W[0][1])
			r6 = fma(K[16], r8, r12)
			r12 = (r9 * W[2][1])
			r8 = (r9 * W[1][1])
			r7 = fma(r10, W[0][2], r5)
			r5 = (r9 * W[3][1])
			r11 = fma(r10, W[2][2], r12)
			r12 = fma(r10, W[1][2], r8)
			r8 = fma(r6, W[0][3], r7)
			r7 = fma(r6, W[2][3], r11)
			r11 = fma(r6, W[1][3], r12)
			r12 = (r8 + W[0][4])
			r8 = fma(r10, W[3][2], r5)
			r5 = (r7 + W[2][4])
			r7 = (r11 + W[1][4])
			r11 = (r12 * W[7][1])
			r13 = fma(r6, W[3][3], r8)
			r8 = (r5 + 0.20000000298023224)
			r5 = fma(r7, W[7][2], r11)
			r11 = (r12 * W[6][1])
			r12 = (r13 + W[3][4])
			r13 = (r9 * W[11][1])
			r14 = fma(r8, W[7][3], r5)
			r5 = fma(r7, W[6][2], r11)
			r11 = (r9 * W[9][1])
			r7 = (r9 * W[8][1])
			r9 = fma(r12, W[7][4], r14)
			r14 = fma(r8, W[6][3], r5)
			r8 = (1.0 / r9)
			r9 = fma(r10, W[11][2], r13)
			r13 = fma(r10, W[9][2], r11)
			r11 = fma(r10, W[8][2], r7)
			r7 = fma(r12, W[6][4], r14)
			r14 = fma(r6, W[11][3], r9)
			r9 = fma(r6, W[9][3], r13)
			r13 = fma(r6, W[8][3], r11)
			r6 = (r7 * r8)
			r7 = (r14 + W[11][4])
			r14 = (r9 + W[9][4])
			r3 = r7
			r9 = (r13 + W[8][4])
			r13 = (r6 * r7)
			r2 = r9
			r4 = r14
			r1 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

