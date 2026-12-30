-- oink.industries
-- lua source: lua/zarev/vp/za0406/ew0406_muzzle__fire_mesh.lua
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
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			r5 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[8] = r13
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[11] = r2
			if r9 then
				r6 = rsq(r10)
				r5 = r6
			end
			r6 = r5
			if r11 then
				r5 = (r13 * D[8][1])
				K[22] = r5
			else
				K[22] = 0
			end
			if r11 then
				r5 = (r13 * D[9][1])
				K[12] = r5
			else
				K[12] = 0
			end
			if r12 then
				r5 = (r2 * D[8][2])
				r10 = r5
			else
				r10 = 0
			end
			K[30] = r10
			if r12 then
				r10 = (r2 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r8 + r7)
			K[18] = r5
			if r11 then
				r11 = (r13 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[11] = r11
			end
			if (not r12) then
				K[18] = 0
			end
			if (not r12) then
				K[30] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[24] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[27] = r12
			else
				K[27] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[24] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[3]
			r6 = A.RandomAttr[2]
			r12 = (r4 * 2.0)
			r11 = floor(r12)
			r12 = (r9 * 2.0)
			r2 = floor(r12)
			r12 = (r11 < 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = (r11 > 0.0)
			r11 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.27000001072883606))
			r5 = (0.0 - r13)
			r13 = (r5 + r11)
			r5 = (r3 + (-0.56000000238418579))
			r11 = (r2 < 0.0)
			r7 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r8 = (r2 > 0.0)
			r2 = (r8 and 1.0 or 0.0)
			r8 = fma(0.27272728504228205, r5, 0.87000000476837158)
			r14 = (r6 * 2.0)
			r15 = fma(r12, 0.72413787787932837, 0.6600000262260437)
			r16 = floor(r14)
			r14 = fma(r11, 2.4444444444444446, 0)
			r17 = fma(r11, 2.4444444444444446, 0)
			r18 = fma(r11, 2.4444444444444446, 0)
			r11 = fma(r12, 0.72413787787932837, 0.6600000262260437)
			r19 = fma(r12, 0.72413787787932837, 0.6600000262260437)
			r12 = fma(0.27272728504228205, r5, 0.87000000476837158)
			r20 = fma(0.27272728504228205, r5, 0.87000000476837158)
			r5 = (0.0 - r7)
			r7 = (r5 + r2)
			r5 = (r6 + r9)
			r2 = (r4 + r9)
			r21 = (r4 + r6)
			r22 = (r3 >= 0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(r5, 0.5, (-0.5))
			r5 = fma(r2, 0.5, (-0.5))
			r2 = (r16 < 0.0)
			r24 = (r2 and 1.0 or 0.0)
			r2 = fma(r21, 0.5, (-0.5))
			r21 = (r3 >= 0.27000001072883606)
			r25 = (r21 and 1.0 or 0.0)
			r21 = (r22 * 0)
			r22 = (r16 > 0.0)
			r16 = (r22 and 1.0 or 0.0)
			r22 = (r5 * 0)
			r5 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r28 = fma(r23, 0, 0)
			r29 = fma(r23, 0, 0)
			r30 = fma(r23, 0, 0)
			r31 = (0.0 - r25)
			r32 = fma(r23, r31, r23)
			r23 = (0.0 - r24)
			r24 = (r23 + r16)
			r23 = (r3 >= 0.56000000238418579)
			r16 = (r23 and 1.0 or 0.0)
			r23 = (r2 * 0)
			r2 = fma(r21, 2.0, 0)
			r21 = fma(r14, r32, r28)
			r28 = fma(r17, r32, r29)
			r29 = (0.0 - r16)
			r17 = fma(r25, r29, r25)
			r25 = fma(r23, 2.0, 0)
			r23 = (r3 >= 1)
			r3 = (r23 and 1.0 or 0.0)
			r23 = (r24 * 0)
			r24 = fma(r18, r32, r30)
			r18 = (r7 * 0)
			r7 = fma(r11, r17, r28)
			r28 = (r13 * 0)
			r13 = (0.0 - r3)
			r11 = fma(r16, r13, r16)
			r16 = (r25 * r23)
			r13 = fma(r15, r17, r21)
			r15 = fma(r19, r17, r24)
			r17 = fma(r8, r11, r7)
			r7 = (r2 * r18)
			r8 = fma(r16, (-2.0), r25)
			r16 = A.ScaleAttr[2]
			r25 = (r23 * r5)
			r23 = (r28 * r27)
			r24 = fma(r22, 2.0, 0)
			r22 = (r18 * r26)
			r18 = fma(r20, r11, r15)
			r20 = fma(r7, (-2.0), r2)
			r7 = fma(r25, (-2.0), r5)
			r25 = fma(r23, (-2.0), r27)
			r27 = (r24 * r28)
			r28 = (r4 + (-0.5))
			r4 = (r9 + (-0.5))
			r9 = fma(r22, (-2.0), r26)
			r26 = (r6 + (-0.5))
			r6 = fma(r12, r11, r13)
			r12 = A.ScaleAttr[3]
			r13 = fma(r27, (-2.0), r24)
			r27 = fma(r28, 0, r7)
			r28 = fma(r4, 0, r25)
			r25 = A.ScaleAttr[4]
			r4 = fma(r26, 6.2831854820251465, r9)
			r9 = A.LocalVecAttr[1]
			r26 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r24 = (r1 + D[2][4])
			r11 = fma(r3, 0.99000000953674316, r17)
			r17 = fma(r3, 0.99000000953674316, r6)
			r6 = fma(r3, 0.99000000953674316, r18)
			r3 = fma(r13, r1, r28)
			r13 = fma(r8, r1, r27)
			r8 = fma(r20, r1, r4)
			r20 = A.LocalPosAttr[1]
			r4 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			r27 = (r11 * r16)
			r16 = (r10 * r17)
			r17 = sin(r3)
			r10 = cos(r3)
			r3 = cos(r13)
			r11 = sin(r13)
			K[16] = (r27 * D[3][3])
			r27 = cos(r8)
			r13 = (r6 * r12)
			r6 = sin(r8)
			K[25] = (r16 * D[3][2])
			r16 = ((-1/0) * r24)
			r8 = exp2(r16)
			r16 = fma((-0), r8, 0)
			r8 = (0.0 - r16)
			r16 = (r8 + r24)
			r8 = (r16 * 1)
			r16 = (r8 * 0)
			r8 = (r16 * 0)
			r12 = (r16 * (-1))
			r28 = (r16 * 0)
			r16 = ((-1/0) * r24)
			r24 = exp2(r16)
			r16 = fma(r24, (-1), 1)
			r24 = fma(r16, r9, r8)
			K[28] = (r13 * D[3][4])
			K[13] = (0.0 - r17)
			K[9] = (r10 * r27)
			K[10] = (r10 * r3)
			r13 = (r3 * r27)
			r9 = (r11 * r6)
			r8 = (r3 * r6)
			r3 = (r11 * r27)
			K[14] = (r10 * r6)
			K[15] = fma(r17, r13, r9)
			K[21] = (r10 * r11)
			r10 = fma(r16, r26, r12)
			r26 = fma(r16, r7, r28)
			r16 = (0.0 - r3)
			K[17] = fma(r17, r8, r16)
			r16 = (0.0 - r8)
			K[29] = fma(r17, r3, r16)
			r16 = fma(r24, r25, r20)
			r24 = fma(r10, r25, r4)
			r10 = fma(r26, r25, r1)
			K[26] = fma(r17, r9, r13)
			r9 = (r16 * D[4][1])
			r13 = (r16 * D[6][1])
			r17 = (r16 * D[5][1])
			r16 = fma(r24, D[4][2], r9)
			r9 = fma(r24, D[6][2], r13)
			r13 = fma(r24, D[5][2], r17)
			r17 = fma(r10, D[4][3], r16)
			r16 = fma(r10, D[5][3], r13)
			K[23] = (r17 + D[4][4])
			r17 = fma(r10, D[6][3], r9)
			K[20] = (r16 + D[5][4])
			K[19] = (r17 + D[6][4])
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
			r8 = (K[25] * r6)
			r6 = (r5 * K[13])
			r9 = fma(r8, K[9], r6)
			r6 = (K[28] * r7)
			r7 = (r5 * K[10])
			r10 = fma(r6, K[14], r9)
			r9 = fma(r8, K[15], r7)
			r7 = (r5 * K[21])
			r11 = fma(K[17], r6, r9)
			r9 = (0.0 + r10)
			r10 = (0.0 * r5)
			r5 = fma(r8, K[29], r7)
			r7 = (0.0 + r11)
			r11 = (r9 * K[22])
			r12 = fma(0.0, r8, r10)
			r8 = fma(K[26], r6, r5)
			r5 = fma(r7, K[30], r11)
			r11 = (r9 * K[12])
			r10 = (0.0 + r8)
			r8 = fma(0.0, r6, r12)
			r6 = (r9 * K[8])
			r9 = fma(r7, K[18], r11)
			r11 = fma(r10, K[27], r5)
			r5 = (r8 + 1.0)
			r8 = fma(r7, K[11], r6)
			r6 = fma(r10, K[7], r9)
			r9 = fma(K[23], r5, r11)
			r11 = fma(r10, K[24], r8)
			r10 = fma(K[20], r5, r6)
			r6 = (r9 * W[0][1])
			r8 = (r9 * W[1][1])
			r7 = fma(K[19], r5, r11)
			r5 = (r9 * W[2][1])
			r11 = (r9 * W[9][1])
			r12 = fma(r10, W[0][2], r6)
			r6 = fma(r10, W[1][2], r8)
			r8 = (r9 * W[3][1])
			r13 = fma(r10, W[2][2], r5)
			r5 = fma(r10, W[9][2], r11)
			r11 = fma(r7, W[0][3], r12)
			r12 = fma(r7, W[1][3], r6)
			r6 = fma(r10, W[3][2], r8)
			r8 = fma(r7, W[2][3], r13)
			r13 = fma(r7, W[9][3], r5)
			r5 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = fma(r7, W[3][3], r6)
			r6 = (r8 + W[2][4])
			r8 = (r5 * W[7][1])
			r14 = (r5 * W[6][1])
			r5 = (r12 + W[3][4])
			r12 = (r6 + 0)
			r6 = fma(r11, W[7][2], r8)
			r8 = fma(r11, W[6][2], r14)
			r14 = (r9 * W[11][1])
			r11 = (r9 * W[8][1])
			r9 = fma(r12, W[7][3], r6)
			r6 = fma(r12, W[6][3], r8)
			r8 = fma(r10, W[11][2], r14)
			r14 = fma(r10, W[8][2], r11)
			r10 = fma(r5, W[7][4], r9)
			r9 = fma(r5, W[6][4], r6)
			r6 = (1.0 / r10)
			r10 = fma(r7, W[11][3], r8)
			r8 = fma(r7, W[8][3], r14)
			r14 = (r10 + W[11][4])
			r10 = (r13 + W[9][4])
			r13 = (r8 + W[8][4])
			r8 = (r9 * r6)
			r9 = (r8 * r14)
			r3 = r13
			r4 = r10
			r1 = r9
			r2 = r14
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

