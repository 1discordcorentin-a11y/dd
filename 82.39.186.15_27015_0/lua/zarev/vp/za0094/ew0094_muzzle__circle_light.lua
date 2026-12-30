-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_muzzle__circle_light.lua
local H = ...
local abs = H.abs
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local sin = H.sin
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[3]
			r2 = A.RandomAttr[2]
			r7 = (r4 * 2.0)
			r8 = floor(r7)
			r7 = (r8 < 0.0)
			r9 = (r7 and 1.0 or 0.0)
			r7 = (r8 > 0.0)
			r8 = (r7 and 1.0 or 0.0)
			r7 = (r3 + 0)
			r10 = (0.0 - r9)
			r9 = (r10 + r8)
			r8 = (r5 * 2.0)
			r10 = (r3 + (-0.28999999165534973))
			r11 = floor(r8)
			r8 = fma(r7, 3.8965518198172089, 0)
			r12 = fma(r7, 3.8965518198172089, 0)
			r13 = fma(r7, 3.8965518198172089, 0)
			r7 = (r3 + (-0.44999998807907104))
			r14 = fma(0.93749987194314321, r10, 1.1299999952316284)
			r15 = (r3 + (-0.63999998569488525))
			r16 = fma(0.36842133331827537, r7, 1.2799999713897705)
			r17 = fma(0.93749987194314321, r10, 1.1299999952316284)
			r18 = fma(0.93749987194314321, r10, 1.1299999952316284)
			r10 = fma(0.36842133331827537, r7, 1.2799999713897705)
			r19 = fma(0.36842133331827537, r7, 1.2799999713897705)
			r7 = fma(0.1388887509151796, r15, 1.3500000238418579)
			r20 = fma(0.1388887509151796, r15, 1.3500000238418579)
			r21 = fma(0.1388887509151796, r15, 1.3500000238418579)
			r15 = (r3 >= 0)
			r22 = (r15 and 1.0 or 0.0)
			r15 = (r3 >= 0.28999999165534973)
			r23 = (r15 and 1.0 or 0.0)
			r15 = (r11 < 0.0)
			r24 = (r15 and 1.0 or 0.0)
			r15 = (r11 > 0.0)
			r11 = (r15 and 1.0 or 0.0)
			r15 = fma(r22, 0, 0)
			r25 = (0.0 - r23)
			r26 = fma(r22, r25, r22)
			r25 = (r4 + r2)
			r27 = (0.0 - r24)
			r24 = (r27 + r11)
			r27 = (r2 * 2.0)
			r11 = fma(r22, 0, 0)
			r28 = floor(r27)
			r27 = fma(r22, 0, 0)
			r22 = fma(r8, r26, r15)
			r15 = (r2 + r5)
			r8 = (r4 + r5)
			r29 = fma(r25, 0.5, (-0.5))
			r25 = (r3 >= 0.44999998807907104)
			r30 = (r25 and 1.0 or 0.0)
			r25 = fma(r15, 0.5, (-0.5))
			r15 = fma(r8, 0.5, (-0.5))
			r8 = (r29 * 0)
			r29 = A.InitRotateAttr[1]
			r31 = A.InitRotateAttr[2]
			r32 = A.InitRotateAttr[3]
			r33 = (r3 >= 0.63999998569488525)
			r34 = (r33 and 1.0 or 0.0)
			r33 = fma(r12, r26, r11)
			r12 = fma(r13, r26, r27)
			r13 = (r28 < 0.0)
			r27 = (r13 and 1.0 or 0.0)
			r13 = (r15 * 0)
			r15 = (r28 > 0.0)
			r28 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r30)
			r26 = fma(r23, r15, r23)
			r15 = (0.0 - r34)
			r23 = fma(r30, r15, r30)
			r15 = (r24 * 0)
			r24 = (0.0 - r27)
			r27 = (r24 + r28)
			r28 = (r25 * 0)
			r25 = fma(r17, r26, r22)
			r22 = fma(r14, r26, r33)
			r14 = A.ScaleAttr[2]
			r33 = (r27 * 0)
			r27 = fma(r8, 2.0, 0)
			r8 = fma(r10, r23, r25)
			r10 = A.ScaleAttr[4]
			r25 = fma(r18, r26, r12)
			r18 = (r33 * r29)
			r12 = fma(r28, 2.0, 0)
			r28 = (r9 * 0)
			r9 = (r27 * r33)
			r33 = fma(r16, r23, r22)
			r16 = A.LocalVecAttr[1]
			r22 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r17 = fma(r19, r23, r25)
			r23 = fma(r18, (-2.0), r29)
			r18 = (r12 * r15)
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = fma(r9, (-2.0), r27)
			r9 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r19 = A.LocalPosAttr[3]
			r25 = (r1 + D[2][4])
			r24 = fma(r13, 2.0, 0)
			r13 = (r15 * r31)
			r15 = fma(r18, (-2.0), r12)
			r12 = (0.0 - r3)
			r18 = fma(r34, r12, r34)
			r12 = (r24 * r28)
			r34 = (r28 * r32)
			r28 = fma(r13, (-2.0), r31)
			r31 = fma(r7, r18, r8)
			r7 = fma(r20, r18, r33)
			r20 = fma(r12, (-2.0), r24)
			r12 = fma(r34, (-2.0), r32)
			r34 = fma(r21, r18, r17)
			r17 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r5 + (-0.5))
			r5 = (r25 * (-0.23446521317051744))
			r21 = exp2(r5)
			r5 = fma((-6.1531303535027346), r21, 6.1531303535027346)
			r21 = (0.0 - r5)
			r5 = (r25 + r21)
			r21 = (r5 * 6.6666677263049641)
			r5 = (r21 * 9.9999997473787516e-05)
			r21 = (r5 * 0)
			r18 = (r5 * 0)
			r32 = (r5 * 1)
			r5 = (r25 * (-0.23446521317051744))
			r25 = exp2(r5)
			r5 = fma(r25, (-6.6666677263049641), 6.6666677263049641)
			r25 = fma(r4, 0, r28)
			r28 = fma(r17, 0, r23)
			r17 = A.ScaleAttr[3]
			r23 = fma(r5, r16, r21)
			r21 = fma(r2, 0, r12)
			r2 = fma(r5, r22, r18)
			r18 = abs(W[16][1])
			r22 = (0.0 == r18)
			r18 = fma(r5, r26, r32)
			r32 = fma(r3, 1.3999999761581421, r31)
			r31 = fma(r23, r10, r9)
			r9 = fma(r20, r1, r21)
			r21 = fma(r2, r10, r27)
			r2 = fma(r3, 1.3999999761581421, r7)
			r7 = fma(r3, 1.3999999761581421, r34)
			r3 = fma(r18, r10, r19)
			r10 = (r31 * D[6][1])
			r19 = (r31 * D[5][1])
			r18 = (r31 * D[4][1])
			r31 = (r6 * r32)
			r32 = (r2 * r14)
			r2 = abs(W[16][3])
			r14 = (0.0 == r2)
			r2 = (r14 and r22)
			r22 = fma(r21, D[6][2], r10)
			r10 = fma(r21, D[5][2], r19)
			r19 = fma(r21, D[4][2], r18)
			r21 = fma(r29, r1, r28)
			r29 = fma(r15, r1, r25)
			r15 = (r7 * r17)
			r17 = fma(r3, D[6][3], r22)
			r22 = fma(r3, D[5][3], r10)
			r10 = fma(r3, D[4][3], r19)
			K[8] = (r31 * D[3][2])
			K[21] = (r32 * D[3][3])
			K[7] = (r15 * D[3][4])
			K[9] = (r17 + D[6][4])
			K[12] = (r22 + D[5][4])
			K[14] = (r10 + D[4][4])
			if r2 then
				r2 = (0.0 > W[16][3])
				r10 = (0.0 > W[16][1])
				r22 = (not r2)
				r2 = (r22 and 0.0 or 3.1415927410125732)
				r22 = r2
				if r10 then
					r10 = (0.0 - r2)
					r2 = (r10 + (-0.0))
					r22 = r2
				end
				r2 = r22
			else
				r22 = abs(W[16][1])
				r10 = (i2f(2139095040) == r22)
				r22 = abs(W[16][3])
				r17 = (i2f(2139095040) == r22)
				r22 = (r17 and r10)
				if r22 then
					r22 = (0.0 > W[16][3])
					r17 = (0.0 > W[16][1])
					r10 = (not r22)
					r22 = (r10 and 0.785398185 or 2.356194496154785)
					r10 = r22
					if r17 then
						r17 = (0.0 - r22)
						r22 = (r17 + (-0.0))
						r10 = r22
					end
					r2 = r10
				else
					r10 = (0.0 > W[16][3])
					r22 = abs(W[16][1])
					r17 = abs(W[16][3])
					r15 = mx(r22, r17)
					r22 = abs(W[16][1])
					r17 = abs(W[16][3])
					r32 = mn(r22, r17)
					r22 = (r15 >= 16.0)
					r17 = r15
					r31 = r32
					if r22 then
						r19 = (r15 * 0.0625)
						r17 = r19
					end
					if r22 then
						r22 = (r32 * 0.0625)
						r31 = r22
					end
					r22 = (1.0 / r17)
					r17 = abs(W[16][1])
					r32 = abs(W[16][3])
					r19 = (r17 > r32)
					r32 = (r22 * r31)
					r31 = (r32 * r32)
					r22 = (r31 + 11.3353882)
					r17 = fma(r31, (-0.8233629465103149), (-5.67486715))
					r15 = fma(r31, r22, 28.84246826171875)
					r22 = fma(r31, r17, (-6.565555095672607))
					r17 = fma(r31, r15, 19.696670532226562)
					r15 = (r31 * r22)
					r31 = (1.0 / r17)
					r17 = (r32 * r15)
					r15 = fma(r31, r17, r32)
					r32 = r15
					if r19 then
						r19 = (0.0 - r15)
						r15 = (r19 + 1.57079637)
						r32 = r15
					end
					r15 = (0.0 > W[16][1])
					r19 = r32
					if r10 then
						r10 = (0.0 - r32)
						r32 = (r10 + 3.14159274)
						r19 = r32
					end
					r2 = r19
					if r15 then
						r15 = (0.0 - r19)
						r19 = (r15 + (-0.0))
						r2 = r19
					end
				end
			end
			r19 = (r29 + r2)
			r29 = cos(r9)
			r2 = cos(r21)
			r15 = sin(r9)
			r9 = sin(r21)
			r21 = cos(r19)
			r32 = sin(r19)
			K[17] = (r29 * r21)
			r19 = (r9 * r32)
			K[20] = (r29 * r2)
			r10 = (r2 * r21)
			r17 = (r9 * r21)
			K[15] = (r29 * r9)
			r9 = (r2 * r32)
			K[13] = (0.0 - r15)
			K[19] = (r29 * r32)
			K[16] = fma(r15, r10, r19)
			r32 = (0.0 - r9)
			K[18] = fma(r15, r17, r32)
			r32 = (0.0 - r17)
			K[10] = fma(r15, r9, r32)
			K[11] = fma(r15, r19, r10)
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
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[7] * r7)
			r7 = (K[21] * r8)
			r8 = (K[8] * r6)
			r6 = (r7 * K[13])
			r9 = (r7 * K[20])
			r10 = (r7 * K[15])
			r7 = fma(r8, K[17], r6)
			r6 = fma(r8, K[16], r9)
			r9 = fma(r8, K[18], r10)
			r8 = fma(K[19], r5, r7)
			r7 = fma(K[10], r5, r6)
			r6 = fma(K[11], r5, r9)
			r5 = (K[14] + r8)
			r8 = (K[12] + r7)
			r7 = (K[9] + r6)
			r6 = (r5 * W[11][1])
			r9 = (r5 * W[10][1])
			r10 = (r5 * W[9][1])
			r11 = (r5 * W[8][1])
			r5 = fma(r8, W[11][2], r6)
			r6 = fma(r8, W[10][2], r9)
			r9 = fma(r8, W[9][2], r10)
			r10 = fma(r8, W[8][2], r11)
			r8 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[10][3], r6)
			r6 = fma(r7, W[9][3], r9)
			r9 = fma(r7, W[8][3], r10)
			r10 = (r8 + W[11][4])
			r8 = (r5 + W[10][4])
			r5 = (r6 + W[9][4])
			r6 = (r9 + W[8][4])
			r2 = r6
			r3 = r5
			r1 = r8
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

