-- oink.industries
-- lua source: lua/zarev/vp/za0404/ew0404_slash__slash_glow_l.lua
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
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r7 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r4)
			r8 = sqrt(r5)
			r9 = sqrt(r7)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			r9 = mn(0.0, r6)
			r12 = D[10][3]
			if r10 then
				r13 = rsq(r4)
				r4 = r13
			else
				r4 = 0
			end
			r13 = r4
			if (not r10) then
				r13 = 0
			end
			K[19] = r13
			if r11 then
				r4 = rsq(r5)
				r5 = r4
			else
				r5 = 0
			end
			r4 = r5
			if r8 then
				r5 = rsq(r7)
				r12 = r5
			end
			r5 = r12
			r12 = (r9 + (-0.0))
			r9 = clamp(r12, 0.0, 1.0)
			if (not r11) then
				r4 = 0
			end
			K[12] = r4
			if (not r8) then
				r5 = 0
			end
			K[24] = r5
			r12 = (r9 + r2)
			if r10 then
				r2 = (r13 * D[8][1])
				K[29] = r2
			else
				K[29] = 0
			end
			if r10 then
				r2 = (r13 * D[9][1])
				K[8] = r2
			else
				K[8] = 0
			end
			if r11 then
				r2 = (r4 * D[8][2])
				K[23] = r2
			else
				K[23] = 0
			end
			if r11 then
				r2 = (r4 * D[9][2])
				K[7] = r2
			else
				K[7] = 0
			end
			if r8 then
				r2 = (r5 * D[8][3])
				r9 = r2
			else
				r9 = 0
			end
			K[20] = r9
			if r8 then
				r9 = (r5 * D[9][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r10 then
				r10 = (r13 * D[10][1])
				K[19] = r10
			end
			if r11 then
				r11 = (r4 * D[10][2])
				K[12] = r11
			end
			if r8 then
				r11 = (r5 * D[10][3])
				K[24] = r11
			end
			if (not r8) then
				K[20] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r6 * 2.0)
			r4 = floor(r5)
			r5 = (r8 * 2.0)
			r10 = floor(r5)
			r5 = (r11 * 2.0)
			r13 = floor(r5)
			r5 = (r4 < 0.0)
			r9 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.090000003576278687))
			r2 = (r10 < 0.0)
			r7 = (r2 and 1.0 or 0.0)
			r2 = (r3 + 0)
			r14 = (r10 > 0.0)
			r10 = (r14 and 1.0 or 0.0)
			r14 = (r3 + (-0.18000000715255737))
			r15 = (r4 > 0.0)
			r4 = (r15 and 1.0 or 0.0)
			r15 = (r13 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r2, 0, 1)
			r17 = (0.0 - r7)
			r7 = (r17 + r10)
			r10 = fma(r2, 4.8888883369940519, 0.40000000596046448)
			r17 = (r13 > 0.0)
			r13 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r9)
			r9 = (r17 + r4)
			r17 = fma(r5, 0, 1)
			r4 = fma(r5, 1.7777779985357127, 0.8399999737739563)
			r18 = fma(r5, 0, 1)
			r5 = (r8 + r11)
			r19 = (0.0 - r16)
			r16 = (r19 + r13)
			r19 = (r6 + r11)
			r13 = (r6 + r8)
			r20 = fma(r2, 0, 1)
			r2 = fma(0, r14, 1)
			r21 = fma(r5, 0.5, (-0.5))
			r5 = fma(r19, 0.5, (-0.5))
			r19 = fma((-0.60975610287965309), r14, 1)
			r22 = fma(0, r14, 1)
			r14 = (r3 >= 0)
			r23 = (r14 and 1.0 or 0.0)
			r14 = (r21 * 0)
			r21 = (r5 * 0)
			r5 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = fma(r13, 0.5, (-0.5))
			r13 = (r3 >= 0.090000003576278687)
			r27 = (r13 and 1.0 or 0.0)
			r13 = fma(r23, (-1), 1)
			r28 = fma(r23, (-0.40000000596046448), 0.40000000596046448)
			r29 = fma(r23, (-1), 1)
			r30 = (r3 >= 0.18000000715255737)
			r31 = (r30 and 1.0 or 0.0)
			r30 = (0.0 - r27)
			r32 = fma(r23, r30, r23)
			r30 = (r26 * 0)
			r26 = (r7 * 0)
			r7 = (0.0 - r31)
			r23 = fma(r27, r7, r27)
			r7 = fma(r14, 2.0, 0)
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			r14 = fma(r10, r32, r28)
			r28 = fma(r30, 2.0, 0)
			r30 = fma(r15, r32, r13)
			r13 = fma(r20, r32, r29)
			r29 = (r16 * 0)
			r16 = (0.0 - r3)
			r32 = fma(r31, r16, r31)
			r31 = A.ScaleAttr[3]
			r16 = fma(r4, r23, r14)
			r4 = (r28 * r26)
			r14 = (r9 * 0)
			r9 = fma(r17, r23, r30)
			r17 = fma(r18, r23, r13)
			r13 = fma(r19, r32, r16)
			r16 = (r7 * r29)
			r19 = (r26 * r5)
			r26 = fma(r4, (-2.0), r28)
			r4 = A.ScaleAttr[2]
			r28 = (r14 * r25)
			r18 = (r29 * r24)
			r29 = fma(r21, 2.0, 0)
			r21 = fma(r22, r32, r17)
			r17 = fma(r16, (-2.0), r7)
			r16 = fma(r19, (-2.0), r5)
			r19 = fma(r28, (-2.0), r25)
			r25 = (r6 + (-0.5))
			r6 = fma(r18, (-2.0), r24)
			r24 = (r29 * r14)
			r14 = (r11 + (-0.5))
			r11 = (r8 + (-0.5))
			r8 = fma(r25, 0, r16)
			r25 = fma(r2, r32, r9)
			r32 = fma(r24, (-2.0), r29)
			r24 = fma(r14, 0, r19)
			r19 = A.ScaleAttr[4]
			r14 = fma(r11, 0, r6)
			r6 = fma(r3, 0.5, r13)
			r13 = (r1 + D[2][4])
			r11 = fma(r3, 1, r21)
			r21 = fma(r3, 1, r25)
			r25 = fma(r32, r1, r24)
			r32 = A.LocalVecAttr[1]
			r24 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r29 = fma(r26, r1, r8)
			r26 = fma(r17, r1, r14)
			r17 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			r8 = (r13 * r13)
			r9 = (r6 * r4)
			r4 = (r12 * r21)
			r21 = cos(r25)
			r12 = sin(r25)
			r25 = (r8 * 0)
			r8 = cos(r29)
			r6 = sin(r29)
			K[16] = (r9 * D[3][3])
			r9 = cos(r26)
			r29 = sin(r26)
			r26 = (r11 * r31)
			r11 = (r25 * 0.5)
			r31 = (r11 * 0)
			K[28] = (r4 * D[3][2])
			r4 = (r25 * 0.5)
			r11 = (r4 * (-1))
			r4 = (r25 * 0.5)
			r25 = (r4 * 0)
			r4 = fma(r13, r32, r25)
			K[14] = (0.0 - r12)
			K[9] = (r21 * r9)
			K[10] = (r26 * D[3][4])
			K[11] = (r21 * r8)
			r26 = (r6 * r29)
			r25 = (r8 * r9)
			r32 = (r8 * r29)
			r8 = (r6 * r9)
			K[17] = (r21 * r29)
			K[15] = (r21 * r6)
			K[21] = fma(r12, r25, r26)
			r6 = fma(r13, r24, r11)
			r11 = fma(r13, r3, r31)
			r13 = (0.0 - r8)
			K[18] = fma(r12, r32, r13)
			r13 = (0.0 - r32)
			K[30] = fma(r12, r8, r13)
			r13 = fma(r4, r19, r17)
			r4 = fma(r6, r19, r14)
			K[25] = fma(r12, r26, r25)
			r26 = (r13 * D[4][1])
			r25 = (r13 * D[6][1])
			r12 = fma(r11, r19, r1)
			r19 = (r13 * D[5][1])
			r13 = fma(r4, D[4][2], r26)
			r26 = fma(r4, D[5][2], r19)
			r19 = fma(r12, D[4][3], r13)
			r13 = fma(r4, D[6][2], r25)
			r4 = fma(r12, D[5][3], r26)
			K[27] = (r19 + D[4][4])
			r19 = fma(r12, D[6][3], r13)
			K[26] = (r4 + D[5][4])
			K[22] = (r19 + D[6][4])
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[16] * r8)
			r8 = (K[28] * r6)
			r6 = (r5 * K[14])
			r9 = fma(r8, K[9], r6)
			r6 = (K[10] * r7)
			r7 = (r5 * K[11])
			r10 = (r5 * K[15])
			r11 = fma(r8, K[21], r7)
			r7 = fma(K[17], r6, r9)
			r9 = fma(r8, K[30], r10)
			r10 = (0.0 * r5)
			r5 = fma(K[18], r6, r11)
			r11 = (0.0 + r7)
			r7 = fma(K[25], r6, r9)
			r9 = (0.0 + r5)
			r5 = (r11 * K[29])
			r12 = fma(0.0, r8, r10)
			r8 = (r11 * K[8])
			r10 = (0.0 + r7)
			r7 = fma(r9, K[23], r5)
			r5 = fma(0.0, r6, r12)
			r6 = (r11 * K[19])
			r11 = fma(r9, K[7], r8)
			r8 = fma(r10, K[20], r7)
			r7 = (r5 + 1.0)
			r5 = fma(r9, K[12], r6)
			r9 = fma(r10, K[13], r11)
			r11 = fma(K[27], r7, r8)
			r8 = fma(r10, K[24], r5)
			r5 = fma(K[26], r7, r9)
			r9 = (r11 * W[0][1])
			r10 = (r11 * W[1][1])
			r6 = fma(K[22], r7, r8)
			r7 = (r11 * W[2][1])
			r8 = (r11 * W[9][1])
			r12 = fma(r5, W[0][2], r9)
			r9 = fma(r5, W[1][2], r10)
			r10 = (r11 * W[3][1])
			r13 = fma(r5, W[2][2], r7)
			r7 = fma(r5, W[9][2], r8)
			r8 = fma(r6, W[0][3], r12)
			r12 = fma(r6, W[1][3], r9)
			r9 = fma(r5, W[3][2], r10)
			r10 = fma(r6, W[2][3], r13)
			r13 = fma(r6, W[9][3], r7)
			r7 = (r8 + W[0][4])
			r8 = (r12 + W[1][4])
			r12 = fma(r6, W[3][3], r9)
			r9 = (r10 + W[2][4])
			r10 = (r7 * W[7][1])
			r14 = (r7 * W[6][1])
			r7 = (r12 + W[3][4])
			r12 = (r9 + 0.10000000149011612)
			r9 = fma(r8, W[7][2], r10)
			r10 = fma(r8, W[6][2], r14)
			r14 = (r11 * W[8][1])
			r8 = fma(r12, W[7][3], r9)
			r9 = (r11 * W[11][1])
			r11 = fma(r12, W[6][3], r10)
			r10 = fma(r5, W[8][2], r14)
			r14 = fma(r7, W[7][4], r8)
			r8 = fma(r5, W[11][2], r9)
			r5 = (1.0 / r14)
			r14 = fma(r7, W[6][4], r11)
			r11 = fma(r6, W[8][3], r10)
			r10 = (r13 + W[9][4])
			r13 = fma(r6, W[11][3], r8)
			r8 = (r11 + W[8][4])
			r11 = (r13 + W[11][4])
			r13 = (r14 * r5)
			r14 = (r13 * r11)
			r3 = r8
			r4 = r10
			r1 = r14
			r2 = r11
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

