-- oink.industries
-- lua source: lua/zarev/vp/za0404/ew0404_slash__slash_base_green_l.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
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
			r9 = (r6 > 0.0)
			r6 = sqrt(r8)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = mn(0.0, r4)
			r12 = r6
			r13 = r8
			r14 = r2
			if r9 then
				r15 = rsq(r7)
				r7 = r15
			else
				r7 = 0
			end
			r15 = (r6 > 0.0)
			r6 = r7
			if r10 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = (r11 + (-0.0))
			r11 = clamp(r7, 0.0, 1.0)
			r7 = r5
			if (not r9) then
				r6 = 0
			end
			K[16] = r6
			if (not r9) then
				r12 = 0
			end
			K[24] = r12
			if (not r10) then
				r7 = 0
			end
			K[21] = r7
			if r15 then
				r12 = rsq(r8)
				r8 = r12
			else
				r8 = 0
			end
			r12 = (r11 + r2)
			if r9 then
				r2 = (r6 * D[8][1])
				K[24] = r2
			end
			if r9 then
				r2 = (r6 * D[9][1])
				K[30] = r2
			else
				K[30] = 0
			end
			if r10 then
				r2 = (r7 * D[8][2])
				r11 = r2
			else
				r11 = 0
			end
			K[13] = r11
			if r10 then
				r11 = (r7 * D[9][2])
				r2 = r11
			else
				r2 = 0
			end
			K[15] = r2
			if r9 then
				r9 = (r6 * D[10][1])
				K[16] = r9
			end
			if r10 then
				r9 = (r7 * D[10][2])
				K[21] = r9
			end
			if (not r10) then
				K[15] = 0
			end
			if (not r10) then
				K[13] = 0
			end
			if (not r15) then
				r13 = 0
			end
			K[14] = r13
			if (not r15) then
				r14 = 0
			end
			K[7] = r14
			if r15 then
				r14 = (r8 * D[8][3])
				K[10] = r14
			else
				K[10] = 0
			end
			if r15 then
				r14 = (r8 * D[9][3])
				K[7] = r14
			end
			if r15 then
				r15 = (r8 * D[10][3])
				K[14] = r15
			end
			r15 = (1.0 / r3)
			r3 = (r1 * r15)
			r15 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r14 = (r4 + r15)
			r13 = (r15 + r8)
			r10 = (r4 + r8)
			r9 = fma(r14, 0.5, (-0.5))
			r14 = fma(r13, 0.5, (-0.5))
			r13 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r7 = floor(r10)
			r10 = (r8 * 2.0)
			r6 = floor(r10)
			r10 = (r15 * 2.0)
			r2 = floor(r10)
			r10 = (r7 < 0.0)
			r11 = (r10 and 1.0 or 0.0)
			r10 = (r7 > 0.0)
			r7 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r11)
			r11 = (r10 + r7)
			r7 = (r6 < 0.0)
			r10 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.090000003576278687))
			r5 = (r2 < 0.0)
			r16 = (r5 and 1.0 or 0.0)
			r5 = (r2 > 0.0)
			r2 = (r5 and 1.0 or 0.0)
			r5 = (r3 + 0)
			r17 = (r6 > 0.0)
			r6 = (r17 and 1.0 or 0.0)
			r17 = fma(r7, 0, 1)
			r18 = fma(r7, 1.7777779985357127, 0.8399999737739563)
			r19 = (0.0 - r16)
			r16 = (r19 + r2)
			r2 = fma(r7, 0, 1)
			r7 = (0.0 - r10)
			r10 = (r7 + r6)
			r6 = (r3 >= 0)
			r7 = (r6 and 1.0 or 0.0)
			r6 = (r3 >= 0.090000003576278687)
			r19 = (r6 and 1.0 or 0.0)
			r6 = fma(r5, 0, 1)
			r20 = fma(r5, 4.8888883369940519, 0.40000000596046448)
			r21 = fma(r5, 0, 1)
			r5 = (r3 + (-0.18000000715255737))
			r22 = fma(r7, (-1), 1)
			r23 = fma(r7, (-0.40000000596046448), 0.40000000596046448)
			r24 = (r9 * 0)
			r9 = fma(r7, (-1), 1)
			r25 = (0.0 - r19)
			r26 = fma(r7, r25, r7)
			r7 = (r14 * 0)
			r14 = A.ScaleAttr[4]
			r25 = (r13 * 0)
			r13 = fma(0, r5, 1)
			r27 = fma((-0.60975610287965309), r5, 1)
			r28 = fma(0, r5, 1)
			r5 = fma(r24, 2.0, 0)
			r24 = fma(r7, 2.0, 0)
			r7 = fma(r25, 2.0, 0)
			r25 = fma(r6, r26, r22)
			r6 = fma(r20, r26, r23)
			r20 = fma(r21, r26, r9)
			r9 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r23 = (r3 >= 0.18000000715255737)
			r22 = (r23 and 1.0 or 0.0)
			r23 = (r11 * 0)
			r11 = (r3 >= 1)
			r3 = (r11 and 1.0 or 0.0)
			r11 = (r16 * 0)
			r16 = (r10 * 0)
			r10 = (0.0 - r22)
			r29 = fma(r19, r10, r19)
			r19 = (0.0 - r3)
			r10 = fma(r22, r19, r22)
			r22 = (r5 * r11)
			r19 = fma(r18, r29, r6)
			r6 = fma(r17, r29, r25)
			r17 = A.ScaleAttr[2]
			r25 = fma(r2, r29, r20)
			r2 = A.ScaleAttr[3]
			r20 = fma(r27, r10, r19)
			r19 = fma(r13, r10, r6)
			r13 = fma(r22, (-2.0), r5)
			r22 = (r1 + D[2][4])
			r5 = (r24 * r16)
			r6 = fma(r28, r10, r25)
			r25 = A.LocalVecAttr[1]
			r28 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r27 = (r11 * r9)
			r11 = (r16 * r21)
			r16 = (r7 * r23)
			r29 = (r22 * r22)
			r18 = fma(r5, (-2.0), r24)
			r24 = (r23 * r26)
			r23 = fma(r27, (-2.0), r9)
			r9 = fma(r11, (-2.0), r21)
			r11 = fma(r3, 0.5, r20)
			r20 = (r29 * 0)
			r29 = fma(r3, 1, r19)
			r19 = fma(r16, (-2.0), r7)
			r16 = fma(r3, 1, r6)
			r3 = fma(r24, (-2.0), r26)
			r24 = (r4 + (-0.5))
			r4 = (r8 + (-0.5))
			r8 = (r15 + (-0.5))
			r15 = (r20 * 0.5)
			r26 = (r15 * (-1))
			r15 = (r20 * 0.5)
			r6 = (r15 * 0)
			r15 = (r20 * 0.5)
			r20 = (r15 * 0)
			r15 = fma(r24, 0, r23)
			r24 = fma(r8, 0, r9)
			r8 = fma(r4, 0, r3)
			r4 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r23 = (r12 * r29)
			r12 = (r11 * r17)
			r17 = fma(r22, r25, r20)
			r20 = fma(r13, r1, r15)
			r15 = fma(r18, r1, r24)
			r18 = fma(r19, r1, r8)
			r8 = fma(r22, r10, r6)
			r10 = fma(r22, r28, r26)
			r26 = (r16 * r2)
			K[8] = (r23 * D[3][2])
			K[27] = (r12 * D[3][3])
			r12 = cos(r20)
			r23 = sin(r20)
			K[28] = (r26 * D[3][4])
			r26 = cos(r15)
			r20 = sin(r15)
			r15 = cos(r18)
			r2 = sin(r18)
			r18 = fma(r10, r14, r3)
			r10 = fma(r17, r14, r4)
			r17 = fma(r8, r14, r9)
			r14 = (r12 * r26)
			r9 = (r23 * r26)
			r8 = (r23 * r20)
			K[22] = (r15 * r26)
			K[23] = (0.0 - r2)
			K[17] = (r15 * r12)
			r26 = (r12 * r20)
			K[19] = (r15 * r23)
			K[20] = (r15 * r20)
			K[29] = fma(r2, r14, r8)
			K[25] = fma(r2, r8, r14)
			r8 = (0.0 - r26)
			K[26] = fma(r2, r9, r8)
			r8 = (0.0 - r9)
			K[9] = fma(r2, r26, r8)
			r26 = (r10 * D[5][1])
			r8 = (r10 * D[6][1])
			r2 = (r10 * D[4][1])
			r10 = fma(r18, D[6][2], r8)
			r8 = fma(r18, D[4][2], r2)
			r2 = fma(r18, D[5][2], r26)
			r18 = fma(r17, D[4][3], r8)
			r8 = fma(r17, D[5][3], r2)
			K[11] = (r18 + D[4][4])
			K[12] = (r8 + D[5][4])
			r8 = fma(r17, D[6][3], r10)
			K[18] = (r8 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r8)
			r8 = (K[27] * r5)
			r5 = (K[28] * r7)
			r7 = (r8 * K[23])
			r9 = fma(r6, K[22], r7)
			r7 = (r8 * K[17])
			r10 = (r8 * K[19])
			r11 = fma(K[20], r5, r9)
			r9 = fma(r6, K[29], r7)
			r7 = (0.0 * r8)
			r8 = fma(r6, K[26], r10)
			r10 = (0.0 + r11)
			r11 = fma(K[9], r5, r9)
			r9 = fma(0.0, r6, r7)
			r6 = fma(K[25], r5, r8)
			r8 = (r10 * K[24])
			r7 = (0.0 + r11)
			r11 = (r10 * K[30])
			r12 = fma(0.0, r5, r9)
			r9 = fma(r7, K[13], r8)
			r8 = (0.0 + r6)
			r6 = fma(r7, K[15], r11)
			r11 = (r10 * K[16])
			r10 = (r12 + 1.0)
			r12 = fma(r8, K[10], r9)
			r9 = fma(r8, K[7], r6)
			r6 = fma(r7, K[21], r11)
			r7 = fma(K[11], r10, r12)
			r12 = fma(K[12], r10, r9)
			r9 = fma(r8, K[14], r6)
			r6 = (r7 * W[11][1])
			r8 = (r7 * W[9][1])
			r11 = (r7 * W[8][1])
			r5 = (r7 * W[10][1])
			r7 = fma(K[18], r10, r9)
			r10 = fma(r12, W[11][2], r6)
			r6 = fma(r12, W[9][2], r8)
			r8 = fma(r12, W[8][2], r11)
			r11 = fma(r12, W[10][2], r5)
			r5 = fma(r7, W[11][3], r10)
			r10 = fma(r7, W[9][3], r6)
			r6 = fma(r7, W[8][3], r8)
			r8 = fma(r7, W[10][3], r11)
			r11 = (r5 + W[11][4])
			r5 = (r10 + W[9][4])
			r10 = (r6 + W[8][4])
			r6 = (r8 + W[10][4])
			r3 = r10
			r4 = r5
			r1 = r6
			r2 = r11
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

