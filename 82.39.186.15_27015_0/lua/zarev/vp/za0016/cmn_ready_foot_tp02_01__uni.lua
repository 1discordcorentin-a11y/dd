-- oink.industries
-- lua source: lua/zarev/vp/za0016/cmn_ready_foot_tp02_01__uni.lua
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
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = (D[8][1] * D[8][1])
			r6 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r7 = (D[9][1] * D[9][1])
			r8 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[9][2], D[9][2], r7)
			r7 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r7)
			r9 = mn(0.0, r4)
			r10 = fma(D[9][3], D[9][3], r5)
			r5 = fma(D[10][3], D[10][3], r8)
			r8 = sqrt(r10)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r5)
			r12 = (r6 > 0.0)
			r13 = (r9 + r2)
			r9 = (r8 > 0.0)
			r8 = r6
			if r12 then
				r6 = rsq(r7)
				r7 = r6
			else
				r7 = 0
			end
			r6 = (r11 > 0.0)
			r11 = r7
			if (not r12) then
				r11 = 0
			end
			K[17] = r11
			if r9 then
				r7 = rsq(r10)
				r10 = r7
			else
				r10 = 0
			end
			r7 = r10
			if r6 then
				r10 = rsq(r5)
				r8 = r10
			end
			r10 = r8
			if r12 then
				r8 = (r11 * D[8][1])
				K[30] = r8
			else
				K[30] = 0
			end
			if r12 then
				r8 = (r11 * D[9][1])
				K[24] = r8
			else
				K[24] = 0
			end
			if r12 then
				r12 = (r11 * D[10][1])
				K[17] = r12
			end
			if (not r9) then
				r7 = 0
			end
			K[9] = r7
			if (not r6) then
				r10 = 0
			end
			K[20] = r10
			if r9 then
				r12 = (r7 * D[8][2])
				K[16] = r12
			else
				K[16] = 0
			end
			if r9 then
				r12 = (r7 * D[9][2])
				K[21] = r12
			else
				K[21] = 0
			end
			if r6 then
				r12 = (r10 * D[8][3])
				K[14] = r12
			else
				K[14] = 0
			end
			if r6 then
				r12 = (r10 * D[9][3])
				K[10] = r12
			else
				K[10] = 0
			end
			if r9 then
				r9 = (r7 * D[10][2])
				K[9] = r9
			end
			if r6 then
				r6 = (r10 * D[10][3])
				K[20] = r6
			end
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = (r4 * 2.0)
			r10 = floor(r6)
			r6 = (r10 < 0.0)
			r9 = (r6 and 1.0 or 0.0)
			r6 = (r10 > 0.0)
			r10 = (r6 and 1.0 or 0.0)
			r6 = (r3 >= 0.63999998569488525)
			r7 = (r6 and 1.0 or 0.0)
			r6 = A.RandomAttr[2]
			r12 = A.RandomAttr[3]
			r11 = (r4 + r6)
			r8 = (r6 + r12)
			r5 = (r4 + r12)
			r2 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r16 = fma(r11, 0.5, (-0.5))
			r11 = fma(r8, 0.5, (-0.5))
			r8 = fma(r5, 0.5, (-0.5))
			r5 = (r2 * D[6][1])
			r17 = (r2 * D[5][1])
			r18 = (r2 * D[4][1])
			r2 = (r11 * 0.034906584769487381)
			r11 = fma(r14, D[6][2], r5)
			r5 = fma(r14, D[5][2], r17)
			r17 = fma(r14, D[4][2], r18)
			r14 = fma(r15, D[6][3], r11)
			r11 = (r8 * 0.052359879016876221)
			K[23] = (r14 + D[6][4])
			r14 = (0.0 - r9)
			r9 = (r14 + r10)
			r14 = fma(r15, D[5][3], r5)
			r5 = fma(r15, D[4][3], r17)
			r17 = (r3 + 0)
			r15 = (r6 * 2.0)
			r10 = floor(r15)
			r15 = fma(0, r17, 1)
			r8 = fma(0, r17, 1)
			r18 = fma(0, r17, 1)
			r17 = (r12 * 2.0)
			r19 = floor(r17)
			r17 = (r16 * 0.052359879016876221)
			r16 = (r9 * 1)
			r9 = (r10 < 0.0)
			r20 = (r9 and 1.0 or 0.0)
			r9 = (r12 + (-0.5))
			r12 = (r3 + (-0.63999998569488525))
			r21 = (r3 + (-0.81000000238418579))
			r22 = (r10 > 0.0)
			r10 = (r22 and 1.0 or 0.0)
			K[11] = (r5 + D[4][4])
			K[13] = (r14 + D[5][4])
			r14 = fma(r12, (-1.5294115584614572), 1)
			r5 = (r19 < 0.0)
			r22 = (r5 and 1.0 or 0.0)
			r5 = fma(r21, (-3.8947369411711561), 0.74000000953674316)
			r23 = (r19 > 0.0)
			r19 = (r23 and 1.0 or 0.0)
			r23 = fma(r21, (-3.8947369411711561), 0.74000000953674316)
			r24 = fma(r12, (-1.5294115584614572), 1)
			r25 = fma(r12, (-1.5294115584614572), 1)
			r12 = fma(r21, (-3.8947369411711561), 0.74000000953674316)
			r21 = (0.0 - r20)
			r20 = (r21 + r10)
			r21 = (0.0 - r22)
			r22 = (r21 + r19)
			r19 = (r3 >= 0)
			r21 = (r19 and 1.0 or 0.0)
			r19 = fma(r21, (-1), 1)
			r10 = fma(r21, (-1), 1)
			r26 = fma(r21, (-1), 1)
			r27 = (0.0 - r7)
			r28 = fma(r21, r27, r21)
			r27 = fma(r8, r28, r10)
			r8 = fma(r18, r28, r26)
			r18 = fma(r15, r28, r19)
			r15 = (r1 * (-0.029146317580716615))
			r1 = fma(r2, 2.0, 0.10471975803375244)
			r2 = fma(r17, 2.0, 0.069813169538974762)
			r17 = fma(r11, 2.0, 0.15707963705062866)
			r11 = (r3 >= 0.81000000238418579)
			r28 = (r11 and 1.0 or 0.0)
			r11 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r10 = (r20 * 1)
			r20 = (r3 >= 1)
			r3 = (r20 and 1.0 or 0.0)
			r20 = exp2(r15)
			r15 = (0.0 - r28)
			r21 = fma(r7, r15, r7)
			r15 = (0.0 - r3)
			r7 = fma(r28, r15, r28)
			r15 = (r2 * r10)
			r28 = (r22 * 1)
			r22 = (r6 + (-0.5))
			r6 = fma(r25, r21, r8)
			r25 = fma(r14, r21, r18)
			r18 = fma(r24, r21, r27)
			r24 = fma(r15, (-2.0), r2)
			r2 = A.ScaleAttr[3]
			r15 = fma(r12, r7, r6)
			r12 = fma(r5, r7, r25)
			r25 = (r16 * r26)
			r5 = fma(r23, r7, r18)
			r18 = (r28 * r19)
			r7 = (r10 * r11)
			r10 = (r1 * r28)
			r28 = (r17 * r16)
			r16 = fma(r25, (-2.0), r26)
			r25 = fma(r18, (-2.0), r19)
			r18 = A.ScaleAttr[2]
			r19 = (r4 + (-0.5))
			r4 = fma(r7, (-2.0), r11)
			r11 = fma(r9, 6.2831854820251465, r16)
			r9 = fma(r20, (-50.000047683761295), 50.000047683761295)
			r20 = fma(r10, (-2.0), r1)
			r10 = fma(r28, (-2.0), r17)
			r17 = fma(r19, 6.2831854820251465, r4)
			r4 = fma(r22, 6.2831854820251465, r25)
			r25 = fma(r3, 0, r12)
			r12 = fma(r3, 0, r5)
			r5 = fma(r24, r9, r17)
			r17 = fma(r10, r9, r11)
			r11 = fma(r20, r9, r4)
			r9 = (r13 * r25)
			r25 = fma(r3, 0, r15)
			r15 = (r12 * r18)
			r18 = cos(r5)
			K[18] = (r9 * D[3][2])
			r9 = cos(r17)
			r12 = sin(r5)
			r5 = (r25 * r2)
			r2 = sin(r11)
			K[15] = (r15 * D[3][3])
			r15 = cos(r11)
			r11 = sin(r17)
			K[12] = (r5 * D[3][4])
			K[8] = (r9 * r18)
			r5 = (r18 * r2)
			r17 = (r18 * r15)
			r18 = (r12 * r15)
			K[7] = (r9 * r12)
			r25 = (r12 * r2)
			K[29] = (r9 * r15)
			K[25] = (r9 * r2)
			K[28] = (0.0 - r11)
			r2 = (0.0 - r5)
			K[27] = fma(r11, r18, r2)
			r2 = (0.0 - r18)
			K[26] = fma(r11, r5, r2)
			K[19] = fma(r11, r17, r25)
			K[22] = fma(r11, r25, r17)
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, (-0.20000000298023224), r5)
			r5 = (K[18] * r6)
			r6 = (K[15] * r8)
			r8 = (K[12] * r7)
			r7 = (r6 * K[28])
			r9 = fma(r5, K[29], r7)
			r7 = (r6 * K[8])
			r10 = fma(K[25], r8, r9)
			r9 = fma(r5, K[19], r7)
			r7 = (r6 * K[7])
			r11 = (0.0 * r6)
			r6 = (0.0 + r10)
			r10 = fma(K[26], r8, r9)
			r9 = fma(r5, K[27], r7)
			r7 = fma(0.0, r5, r11)
			r5 = (r6 * K[17])
			r11 = (0.0 + r10)
			r10 = (r6 * K[24])
			r12 = (r6 * K[30])
			r6 = fma(K[22], r8, r9)
			r9 = fma(r11, K[9], r5)
			r5 = fma(r11, K[21], r10)
			r10 = fma(r11, K[16], r12)
			r12 = (0.0 + r6)
			r6 = fma(0.0, r8, r7)
			r8 = fma(r12, K[20], r9)
			r9 = fma(r12, K[10], r5)
			r5 = fma(r12, K[14], r10)
			r10 = (r6 + 1.0)
			r6 = fma(K[11], r10, r5)
			r5 = fma(K[23], r10, r8)
			r8 = fma(K[13], r10, r9)
			r10 = (r6 * W[11][1])
			r9 = (r6 * W[10][1])
			r12 = (r6 * W[9][1])
			r7 = (r6 * W[8][1])
			r6 = fma(r8, W[11][2], r10)
			r10 = fma(r8, W[10][2], r9)
			r9 = fma(r8, W[9][2], r12)
			r12 = fma(r8, W[8][2], r7)
			r8 = fma(r5, W[11][3], r6)
			r6 = fma(r5, W[10][3], r10)
			r10 = fma(r5, W[9][3], r9)
			r9 = fma(r5, W[8][3], r12)
			r12 = (r8 + W[11][4])
			r8 = (r6 + W[10][4])
			r6 = (r10 + W[9][4])
			r10 = (r9 + W[8][4])
			r2 = r10
			r4 = r6
			r1 = r8
			r3 = r12
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

